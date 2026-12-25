"""RITHM-2.11 R66-T46 finite-sample persistence identification (synthetic, pre-registered).

World H of T45: two actors, route-A gate Q in {1/10, 1/2} with weights {1/4, 3/4}, route-B gate
3/10, baseline switch s=1/10. Baseline dose is 0. Shock z persists with probability rho and is
redrawn from the world weights otherwise. Exact stationary arithmetic is Fraction; the finite
sample study is a fixed-seed numpy simulation (PCG64). No empirical or participant data.
Run: python ruby/rithm211/r66_t46_finite_persistence.py
"""
import json
from fractions import Fraction as F
from pathlib import Path

import numpy as np

S = F(1, 10)
QB = F(3, 10)
COST = [F(2, 5), F(11, 10), F(4)]
BASELINE = F(33, 20)
WORLD_H = [(F(1, 10), F(1, 4)), (F(1, 2), F(3, 4))]
VAR_Q = F(3, 100)
OUT = Path(__file__).resolve().parent / "R66_T46_RESULTS.json"


def transition(world, dose, rho):
    """6-state (n, z) transition matrix; rows sum to one. rho in [0, 1)."""
    if not (0 <= rho < 1):
        raise ValueError("rho must be in [0, 1)")
    states = [(n, z) for n in range(3) for z in range(len(world))]
    idx = {s: i for i, s in enumerate(states)}
    M = [[F(0)] * len(states) for _ in states]
    for n, z in states:
        q = world[z][0]
        a = S * (q + dose * (1 - q)) / q
        b = S * (QB + dose * (1 - QB)) / QB
        probs = [a] * n + [b] * (2 - n)
        for sw in ([0, 0], [0, 1], [1, 0], [1, 1]):
            p = F(1)
            for x, k in zip(probs, sw):
                p *= x if k == 1 else 1 - x
            nxt = 0
            for i, k in enumerate(sw):
                if i < n:
                    nxt += 0 if k == 1 else 1
                else:
                    nxt += 1 if k == 1 else 0
            for zz in range(len(world)):
                kz = (1 - rho) * world[zz][1] + (rho if z == zz else 0)
                M[idx[(n, z)]][idx[(nxt, zz)]] += p * kz
    return M, states


def stationary(M):
    """Exact stationary distribution by Gaussian elimination (normalisation in last row)."""
    size = len(M)
    A = [[M[j][i] - (1 if i == j else 0) for j in range(size)] + [F(0)] for i in range(size)]
    A[-1] = [F(1)] * size + [F(1)]
    for i in range(size):
        piv = next(j for j in range(i, size) if A[j][i] != 0)
        A[i], A[piv] = A[piv], A[i]
        v = A[i][i]
        A[i] = [x / v for x in A[i]]
        for j in range(size):
            if i != j and A[j][i] != 0:
                f = A[j][i]
                A[j] = [x - f * y for x, y in zip(A[j], A[i])]
    return [row[-1] for row in A]


def stationary_cost(world, dose, rho):
    M, states = transition(world, dose, rho)
    pi = stationary(M)
    return sum(pi[i] * COST[states[i][0]] for i in range(len(states)))


def rho_star_bracket(steps=60):
    """Exact rational bracket of the unique rho in (0, 1/2) with C_full(rho) = baseline."""
    lo, hi = F(0), F(1, 2)
    for _ in range(steps):
        mid = (lo + hi) / 2
        if stationary_cost(WORLD_H, 1, mid) < BASELINE:
            lo = mid
        else:
            hi = mid
    return lo, hi


def grid_slope_bound(grid=1000):
    """Max secant slope of C_full on the rho=i/grid grid in [0, 1-1/grid] (numeric proxy)."""
    prev = stationary_cost(WORLD_H, 1, F(0))
    best = F(0)
    for i in range(1, grid):
        cur = stationary_cost(WORLD_H, 1, F(i, grid))
        best = max(best, (cur - prev) * grid)
        prev = cur
    return best


def exact_summary():
    lo, hi = rho_star_bracket()
    r = float(lo)
    points = [F(0), F(1, 4), F(1, 2), F(9, 10), F(99, 100)]
    costs = {str(p): {"exact": str(stationary_cost(WORLD_H, 1, p)),
                      "decimal": float(stationary_cost(WORLD_H, 1, p))} for p in points}
    slope = grid_slope_bound()
    return {
        "baseline_exact": str(BASELINE),
        "full_release_cost": costs,
        "rho_star_bracket": {"lo_exact": str(lo), "hi_exact": str(hi),
                             "lo_decimal": float(lo), "hi_decimal": float(hi),
                             "rho_star_decimal": r},
        "grid_slope_bound": {"grid": 1000, "max_secant_exact": str(slope),
                             "decimal": float(slope)},
    }


S_FLOAT = float(S)
QB_FLOAT = float(QB)
QS = np.array([float(q) for q, _ in WORLD_H])
WS = np.array([float(w) for _, w in WORLD_H])


def simulate(rho_path, groups, periods, rng):
    """Baseline (dose 0) trajectories. rho_path[t] is the persistence of transition t -> t+1."""
    route_a = rng.random((groups, 2)) < 0.5
    z = (rng.random(groups) >= WS[0]).astype(np.int8)
    q = QS[z]
    on_a = np.zeros((groups, periods + 2, 2), dtype=bool)
    gate = np.zeros((groups, periods + 2, 2), dtype=bool)
    for t in range(periods + 2):
        on_a[:, t] = route_a
        sw = rng.random((groups, 2)) < S_FLOAT
        p_gate = np.where(route_a, q[:, None] - S_FLOAT, QB_FLOAT - S_FLOAT)
        gate[:, t] = (~sw) & (rng.random((groups, 2)) < p_gate / (1 - S_FLOAT))
        route_a = route_a ^ sw
        rho = rho_path[min(t, len(rho_path) - 1)]
        stay = rng.random(groups) < rho
        redraw = (rng.random(groups) >= WS[0]).astype(np.int8)
        z = np.where(stay, z, redraw)
        q = QS[z]
    return on_a, gate


def estimate(on_a, gate, periods):
    """V_hat (cross-actor, both on A) and L_hat (lag gate pairs, two no-switch periods on A)."""
    both = on_a[:, :periods, :].all(2)
    r0 = gate[:, :periods, 0][both].astype(float)
    r1 = gate[:, :periods, 1][both].astype(float)
    v_hat = (r0 * r1).mean() - r0.mean() * r1.mean() if len(r0) > 1 else np.nan
    keep = on_a[:, :periods, :] & on_a[:, 1:periods + 1, :] & on_a[:, 2:periods + 2, :]
    g0 = gate[:, :periods, :][keep].astype(float)
    g1 = gate[:, 1:periods + 1, :][keep].astype(float)
    l_hat = (g0 * g1).mean() - g0.mean() * g1.mean() if len(g0) > 1 else np.nan
    return v_hat, l_hat


def summarise(values):
    a = np.asarray(values, dtype=float)
    finite = a[np.isfinite(a)]
    q05, q50, q95 = np.quantile(finite, [0.05, 0.5, 0.95])
    return {"mean": float(finite.mean()), "sd": float(finite.std(ddof=1)),
            "q05": float(q05), "q50": float(q50), "q95": float(q95),
            "nan_fraction": float(np.mean(~np.isfinite(a))), "n": int(len(a))}


def regret(cost, release):
    """Welfare loss relative to the oracle (baseline vs full release) in T45 cost units."""
    up = max(0.0, cost - float(BASELINE))
    down = max(0.0, float(BASELINE) - cost)
    return up if release else down


def run_finite_sample(design, seed):
    rng = np.random.default_rng(seed)
    rows = []
    for n, reps in design:
        groups = n // 40
        for rho in [0.0, 0.25, None, 0.5, 0.9]:
            true_rho = float(rho_star_bracket()[0]) if rho is None else rho
            rho_path = [true_rho]
            known, plug = [], []
            for _ in range(reps):
                v_hat, l_hat = estimate(*simulate(rho_path, groups, 40, rng), 40)
                known.append(27.0 * l_hat)
                plug.append((1 - S_FLOAT) ** 2 * l_hat / v_hat if v_hat > 0 else np.nan)
            k = np.asarray(known)
            cost = float(stationary_cost(WORLD_H, 1, F(str(true_rho)))) if rho is not None \
                else float(stationary_cost(WORLD_H, 1, rho_star_bracket()[0]))
            release_k = k < float(rho_star_bracket()[0])
            p_rel = float(release_k.mean())
            rows.append({
                "N_group_periods": n, "groups": groups, "true_rho": true_rho,
                "is_threshold_cell": rho is None,
                "rho_hat_known": summarise(known), "rho_hat_plug": summarise(plug),
                "p_release_known": p_rel,
                "p_release_plug": float(np.mean(np.asarray(plug) < float(rho_star_bracket()[0]))),
                "expected_regret_known": float(np.mean([regret(cost, bool(r)) for r in release_k])),
                "always_stay_regret": max(0.0, float(BASELINE) - cost),
                "always_release_regret": max(0.0, cost - float(BASELINE)),
                "cost_full": cost,
            })
    return rows


def run_drift(seed):
    rng = np.random.default_rng(seed)
    threshold = float(rho_star_bracket()[0])
    slope = float(grid_slope_bound())
    rows = []
    for lam in (0.2, 0.5):
        path = [0.0] * 40
        cut = int(round(40 * (1 - lam)))
        for t in range(cut, 40):
            path[t] = 0.9
        vals = []
        for _ in range(300):
            v_hat, l_hat = estimate(*simulate(path, 4000, 40, rng), 40)
            vals.append(27.0 * l_hat)
        a = np.asarray(vals)
        current = float(stationary_cost(WORLD_H, 1, F(9, 10)))
        pooled_target = float(lam * 0.9)
        rows.append({
            "lambda_final_regime": lam, "regime_rho": [0.0, 0.9], "cut_period": cut,
            "pooled_rho_hat": summarise(vals),
            "weighted_target": pooled_target,
            "p_release": float(np.mean(a < threshold)),
            "current_cost_full": current,
            "pooled_target_cost_full": float(stationary_cost(WORLD_H, 1, F(str(pooled_target)))),
            "decision_reversal": bool(np.mean(a < threshold) > 0.9 and current > float(BASELINE)),
            "current_regime_loss_if_release": max(0.0, current - float(BASELINE)),
            "slope_bound_on_transport_error": slope * abs(0.9 - pooled_target),
            "actual_transport_error": abs(current - float(stationary_cost(WORLD_H, 1, F(str(pooled_target))))),
        })
    return rows


DESIGN = [(2000, 1500), (10000, 800), (50000, 300)]


def main():
    result = {
        "title": "RITHM-2.11 R66-T46 finite-sample persistence identification",
        "seed_finite_sample": 20261225, "seed_drift": 20261226,
        "periods": 40, "design": [{"N": n, "replicates": r} for n, r in DESIGN],
        "exact": exact_summary(),
        "finite_sample": run_finite_sample(DESIGN, 20261225),
        "drift": run_drift(20261226),
    }
    OUT.write_text(json.dumps(result, indent=2, allow_nan=False) + "\n")
    print(json.dumps(result["exact"], indent=2))
    for row in result["finite_sample"]:
        k, p = row["rho_hat_known"], row["rho_hat_plug"]
        print(f"N={row['N_group_periods']:5d} rho={row['true_rho']:.3f} "
              f"known bias={k['mean']-row['true_rho']:+.4f} sd={k['sd']:.4f} "
              f"plug sd={p['sd']:.4f} P(release)={row['p_release_known']:.3f} "
              f"regret={row['expected_regret_known']:.5f}")
    for row in result["drift"]:
        print("drift", row["lambda_final_regime"], row["pooled_rho_hat"]["mean"],
              row["p_release"], row["decision_reversal"], row["actual_transport_error"])


if __name__ == "__main__":
    main()

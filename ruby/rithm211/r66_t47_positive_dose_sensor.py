"""RITHM-2.11 R66-T47 positive-dose joint sensor under persistent shocks (synthetic).

World H of T45/T46: two actors, route-A gate Q in {1/10, 1/2} with weights {1/4, 3/4},
route-B gate 3/10, baseline switch s=1/10, baseline stationary cost 33/20. The common shock
z persists with probability rho and is redrawn from the world weights otherwise. At a positive
dose d the natural trajectory observes both actors each period; conditioning on both actors on
route A (n=2) gives the T43 joint moments (a_star, c_star), which invert to the apparent fiber
point (u_app, v_app) = (4, 28) at rho=0 and leave the T43 fiber for rho>0.

Exact Fraction objects: dose-d stationary cost C_d(rho), conditional moments a_star/c_star and
d a_star / d rho, apparent (u_app, v_app) and fiber excess v_app - h(u_app), the unconditional
switch-count moments E[K] and dE[K]/drho, and exact long-run (Markov additive) variances giving
the delta-method per-group-period precision c = SD(rho_hat)*sqrt(M) of the two dose-d sensors.
Fixed-seed numpy confirmation: PCG64 seed 20261228. No empirical or participant data.

Run: python ruby/rithm211/r66_t47_positive_dose_sensor.py
"""
from __future__ import annotations

import json
import math
from fractions import Fraction as F
from itertools import product
from pathlib import Path

import numpy as np

from r66_t46_finite_persistence import (
    BASELINE, COST, QB, S, WORLD_H, rho_star_bracket, stationary, stationary_cost,
)

DOSE_GRID = (F(1, 4), F(1, 2), F(1))
RHO_GRID = (F(0), F(1, 4), F(1, 2), F(3, 4), F(9, 10))
STATES = [(n, z) for n in range(3) for z in range(2)]
IDX = {s: i for i, s in enumerate(STATES)}
LOWER_U = F(19, 7)
UPPER_U = F(4)
PERIODS = 40
DESIGN = [(2000, 1500), (10000, 800)]
DOSE_SIM = (0.25, 0.5, 1.0)
RHO_SIM = (0.0, 0.25, 0.5, 0.9)
SEED = 20261228
OUT = Path(__file__).resolve().parent / "R66_T47_RESULTS.json"


def switch_next(n: int, sw: tuple[int, int]) -> tuple[int, int]:
    """Next route-A count n' and switch count K given current count n and switch vector sw."""
    nxt = 0
    for i, k in enumerate(sw):
        if i < n:
            nxt += 0 if k == 1 else 1
        else:
            nxt += 1 if k == 1 else 0
    return nxt, sw[0] + sw[1]


def dose_rates(dose: F) -> tuple[list[F], F]:
    """Per-state route-A switch probability a_z (z=0,1) and route-B switch probability b."""
    a = [S * (q + dose * (1 - q)) / q for q, _ in WORLD_H]
    b = S * (QB + dose * (1 - QB)) / QB
    return a, b


def switch_plans(dose: F) -> list[tuple]:
    """(state index, z, next count n', K, probability) over the 6 states x 4 switch patterns."""
    a, b = dose_rates(dose)
    plans = []
    for (n, z) in STATES:
        probs = [a[z]] * n + [b] * (2 - n)
        plans += [(2 * n + z, z, nxt, K, math.prod(x if k else 1 - x for x, k in zip(probs, sw)))
                  for sw in product((0, 1), repeat=2) for nxt, K in [switch_next(n, sw)]]
    return plans


def transition_with_deriv(dose: F, rho: F) -> tuple[list[list[F]], list[list[F]]]:
    """Exact 6-state (n, z) transition matrix P and its rho-derivative dP/drho at (dose, rho)."""
    P = [[F(0)] * 6 for _ in range(6)]
    dP = [[F(0)] * 6 for _ in range(6)]
    for (si, z, nxt, _, p), zz in product(switch_plans(dose), range(2)):
        kz = (1 - rho) * WORLD_H[zz][1] + (rho if z == zz else 0)
        dkz = (1 if z == zz else 0) - WORLD_H[zz][1]
        sp = 2 * nxt + zz
        P[si][sp] += p * kz
        dP[si][sp] += p * dkz
    return P, dP


def solve_linear(A: list[list[F]], b: list[F]) -> list[F]:
    """Exact Gaussian elimination with partial pivoting for a nonsingular small system."""
    size = len(A)
    M = [row[:] + [b[i]] for i, row in enumerate(A)]
    for i in range(size):
        piv = next(j for j in range(i, size) if M[j][i] != 0)
        M[i], M[piv] = M[piv], M[i]
        v = M[i][i]
        M[i] = [x / v for x in M[i]]
        row_i = M[i]
        M = [row if (j == i or row[i] == 0) else
             [x - row[i] * y for x, y in zip(row, row_i)] for j, row in enumerate(M)]
    return [row[-1] for row in M]


def stationary_deriv(P: list[list[F]], dP: list[list[F]], pi: list[F]) -> list[F]:
    """Exact d pi / d rho solving pi' (I - P) = pi P' with sum(pi') = 0."""
    At = [[(1 if i == j else 0) - P[j][i] for j in range(6)] for i in range(6)]
    At[-1] = [F(1)] * 6
    rhs = [sum(pi[k] * dP[k][i] for k in range(6)) for i in range(6)]
    rhs[-1] = F(0)
    return solve_linear(At, rhs)


def poisson_solve(P: list[list[F]], b: list[F]) -> list[F]:
    """Solve (I - P) h = b (b orthogonal to pi) with h[last] = 0."""
    A = [[(1 if i == j else 0) - P[i][j] for j in range(6)] for i in range(6)]
    A[-1] = [F(1)] * 6
    rhs = b[:]
    rhs[-1] = F(0)
    return solve_linear(A, rhs)


def emission_tables(dose: F, rho: F, a_star: F) -> tuple[list, list, list, list]:
    """Joint (state -> state') weighted moments of the conditional sensor Y and of K.

    Y = 1{n=2} * ((sw1 + sw2)/2 - a_star) per group-period; K = sw1 + sw2. Each table holds
    sum over switch patterns and z transitions of probability * moment (before dividing by P).
    """
    ym = [[F(0)] * 6 for _ in range(6)]
    y2 = [[F(0)] * 6 for _ in range(6)]
    km = [[F(0)] * 6 for _ in range(6)]
    k2 = [[F(0)] * 6 for _ in range(6)]
    for (si, z, nxt, K, mass_sw), zz in product(switch_plans(dose), range(2)):
        kz = (1 - rho) * WORLD_H[zz][1] + (rho if z == zz else 0)
        if kz == 0:
            continue
        sp = 2 * nxt + zz
        mass = mass_sw * kz
        km[si][sp] += mass * K
        k2[si][sp] += mass * K * K
        if si // 2 == 2:
            y = F(K, 2) - a_star
            ym[si][sp] += mass * y
            y2[si][sp] += mass * y * y
    return ym, y2, km, k2


def long_run_variance(P: list[list[F]], pi: list[F], mom1: list, mom2: list) -> tuple[F, F]:
    """Exact mean and long-run variance of a Markov additive functional on the 6-state chain."""
    mean = [[F(0)] * 6 for _ in range(6)]
    var = [[F(0)] * 6 for _ in range(6)]
    for s, sp in product(range(6), repeat=2):
        if P[s][sp] == 0:
            continue
        m1 = mom1[s][sp] / P[s][sp]
        m2 = mom2[s][sp] / P[s][sp]
        mean[s][sp] = m1
        var[s][sp] = m2 - m1 * m1
    mu = sum(pi[s] * P[s][sp] * mean[s][sp] for s in range(6) for sp in range(6))
    b_vec = [sum(P[s][sp] * mean[s][sp] for sp in range(6)) - mu for s in range(6)]
    h = poisson_solve(P, b_vec)
    sig2 = sum(pi[s] * P[s][sp] * ((mean[s][sp] - mu + h[sp] - h[s]) ** 2 + var[s][sp])
               for s in range(6) for sp in range(6))
    return mu, sig2


def apparent_fiber(dose, a_val, c_val) -> dict:
    """T43 inversion (u, v) from joint moments (a, c) and T43 fiber feasibility."""
    u = (10 * a_val - 1 + dose) / dose
    v = (100 * c_val - (1 - dose) ** 2 - 2 * dose * (1 - dose) * u) / dose ** 2
    lo = (19 * u * u - 80 * u + 100) / 3
    hi = (-2 * u * u + 61 * u - 128) / 3
    feasible = bool((LOWER_U <= u <= UPPER_U) and (lo <= v <= hi))
    return dict(u=u, v=v, lower=lo, upper=hi, excess=v - hi, feasible=feasible)


def conditional_law(dose: F, rho: F) -> dict:
    """Exact n=2 conditional moments a_star, c_star and derivatives for one (dose, rho)."""
    P, dP = transition_with_deriv(dose, rho)
    pi = stationary(P)
    dpi = stationary_deriv(P, dP, pi)
    a, _ = dose_rates(dose)
    i2 = [i for i, (n, _) in enumerate(STATES) if n == 2]
    pi2 = sum(pi[i] for i in i2)
    dpi2 = sum(dpi[i] for i in i2)
    mass_a = sum(pi[i] * a[STATES[i][1]] for i in i2)
    dmass_a = sum(dpi[i] * a[STATES[i][1]] for i in i2)
    a_star = mass_a / pi2
    da_star = (dmass_a * pi2 - mass_a * dpi2) / pi2 ** 2
    c_star = sum(pi[i] * a[STATES[i][1]] ** 2 for i in i2) / pi2
    return dict(P=P, pi=pi, dpi=dpi, pi2=pi2, a_star=a_star, da_star=da_star, c_star=c_star)


def exact_cell(dose: F, rho: F) -> dict:
    """Exact law, apparent fiber and precision objects for one (dose, rho) world-H cell."""
    law = conditional_law(dose, rho)
    P, pi, dpi = law["P"], law["pi"], law["dpi"]
    a_star, da_star, c_star, pi2 = law["a_star"], law["da_star"], law["c_star"], law["pi2"]
    a, b = dose_rates(dose)
    fiber = apparent_fiber(dose, a_star, c_star)
    ym, y2, km, k2 = emission_tables(dose, rho, a_star)
    _, sig2_y = long_run_variance(P, pi, ym, y2)
    mu_k, sig2_k = long_run_variance(P, pi, km, k2)
    d_mu_k = sum(dpi[i] * (STATES[i][0] * a[STATES[i][1]] + (2 - STATES[i][0]) * b)
                 for i in range(6))
    cost = stationary_cost(WORLD_H, dose, rho)
    c_cond = math.sqrt(float(sig2_y)) / float(pi2) / abs(float(da_star))
    c_k = math.sqrt(float(sig2_k)) / abs(float(d_mu_k))
    return dict(
        dose=dose, rho=rho, cost=cost, welfare=cost - BASELINE,
        pi2=pi2, a_star=a_star, c_star=c_star, da_star=da_star,
        u_app=fiber["u"], v_app=fiber["v"], lower=fiber["lower"], upper=fiber["upper"],
        excess=fiber["excess"], feasible=fiber["feasible"],
        ek=mu_k, dek=d_mu_k, c_cond=c_cond, c_k=c_k,
    )


def _cell_json(cell: dict) -> dict:
    return dict(
        dose=str(cell["dose"]), rho=str(cell["rho"]),
        cost_exact=str(cell["cost"]), cost_decimal=float(cell["cost"]),
        welfare_change_exact=str(cell["welfare"]),
        welfare_change_decimal=float(cell["welfare"]),
        pi2_exact=str(cell["pi2"]), pi2_decimal=float(cell["pi2"]),
        a_star_exact=str(cell["a_star"]), a_star_decimal=float(cell["a_star"]),
        c_star_exact=str(cell["c_star"]), c_star_decimal=float(cell["c_star"]),
        da_star_exact=str(cell["da_star"]), da_star_decimal=float(cell["da_star"]),
        u_app_exact=str(cell["u_app"]), u_app_decimal=float(cell["u_app"]),
        v_app_exact=str(cell["v_app"]), v_app_decimal=float(cell["v_app"]),
        upper_exact=str(cell["upper"]), upper_decimal=float(cell["upper"]),
        excess_exact=str(cell["excess"]), excess_decimal=float(cell["excess"]),
        fiber_feasible=cell["feasible"],
        e_k_exact=str(cell["ek"]), e_k_decimal=float(cell["ek"]),
        de_k_drho_exact=str(cell["dek"]), de_k_drho_decimal=float(cell["dek"]),
        c_cond_delta_method=cell["c_cond"], c_k_delta_method=cell["c_k"],
    )


def fine_scan(dose: F, steps: int = 200) -> dict:
    """Exact rho=i/steps scan: derivative sign, feasibility and excess range for one dose."""
    rows = []
    for i in range(steps):
        law = conditional_law(dose, F(i, steps))
        fiber = apparent_fiber(dose, law["a_star"], law["c_star"])
        rows.append((law["a_star"], law["da_star"], fiber["feasible"], fiber["excess"]))
    strictly_dec = all(b[0] < a[0] for a, b in zip(rows, rows[1:]))
    neg_deriv = all(r[1] < 0 for r in rows[1:])
    feas_only_zero = (rows[0][2] is True) and all(r[2] is False for r in rows[1:])
    min_excess_pos = min(float(r[3]) for r in rows[1:])
    return dict(dose=str(dose), steps=steps, strictly_decreasing=strictly_dec,
                derivative_negative_on_grid=neg_deriv,
                feasible_only_at_rho_zero=feas_only_zero,
                min_excess_above_zero_decimal=min_excess_pos)


def float_switch_plans(dose: float) -> list[tuple]:
    """Float (state index, z, next n', probability) plans for the numeric lookup table."""
    qs = [float(q) for q, _ in WORLD_H]
    s_prob, qb = float(S), float(QB)
    a = [s_prob * (q + dose * (1 - q)) / q for q in qs]
    b = s_prob * (qb + dose * (1 - qb)) / qb
    plans = []
    for (n, z) in STATES:
        probs = [a[z]] * n + [b] * (2 - n)
        plans += [(2 * n + z, z, switch_next(n, sw)[0],
                   math.prod(x if k else 1.0 - x for x, k in zip(probs, sw)))
                  for sw in product((0, 1), repeat=2)]
    return plans


def float_a_star(dose: float, rho: float) -> float:
    """Float 6-state stationary conditional a_star(dose, rho) for table building."""
    ws = [float(w) for _, w in WORLD_H]
    qs = [float(q) for q, _ in WORLD_H]
    s_prob, qb = float(S), float(QB)
    a = [s_prob * (q + dose * (1 - q)) / q for q in qs]
    P = np.zeros((6, 6))
    for (si, z, nxt, p), zz in product(float_switch_plans(dose), range(2)):
        kz = (1 - rho) * ws[zz] + (rho if z == zz else 0.0)
        P[si, 2 * nxt + zz] += p * kz
    A = P.T - np.eye(6)
    A[-1] = 1.0
    rhs = np.zeros(6)
    rhs[-1] = 1.0
    pi = np.linalg.solve(A, rhs)
    i2 = [i for i, (n, _) in enumerate(STATES) if n == 2]
    pi2 = sum(pi[i] for i in i2)
    return sum(pi[i] * a[STATES[i][1]] for i in i2) / pi2


def rho_lookup(dose: float, steps: int = 2000) -> tuple[np.ndarray, np.ndarray]:
    """Monotone decreasing table rho grid -> a_star for fast inversion."""
    grid = np.linspace(0.0, 0.9995, steps + 1)
    vals = np.array([float_a_star(dose, float(r)) for r in grid])
    return grid, vals


def simulate(dose: float, rho: float, groups: int, periods: int, rng) -> tuple:
    """Natural-trajectory simulation at constant dose; returns on-A, switch, both-switch masks."""
    qs = np.array([float(q) for q, _ in WORLD_H])
    ws = np.array([float(w) for _, w in WORLD_H])
    s_prob, qb = float(S), float(QB)
    route_a = rng.random((groups, 2)) < 0.5
    z = (rng.random(groups) >= ws[0]).astype(np.int8)
    on_a = np.zeros((groups, periods, 2), dtype=bool)
    sw = np.zeros((groups, periods, 2), dtype=bool)
    both_sw = np.zeros((groups, periods), dtype=bool)
    for t in range(periods):
        on_a[:, t] = route_a
        q = qs[z]
        qd = q + dose * (1 - q)
        a_a = s_prob * qd / q
        b_b = s_prob * (qb + dose * (1 - qb)) / qb
        swp = np.where(route_a, a_a[:, None], b_b)
        s = rng.random((groups, 2)) < swp
        sw[:, t] = s
        both_sw[:, t] = s[:, 0] & s[:, 1]
        route_a = route_a ^ s
        stay = rng.random(groups) < rho
        redraw = (rng.random(groups) >= ws[0]).astype(np.int8)
        z = np.where(stay, z, redraw)
    return on_a, sw, both_sw


def conditional_moments(on_a: np.ndarray, sw: np.ndarray, both_sw: np.ndarray) -> tuple:
    """Sample conditional-on-both-on-A moments a_hat, c_hat and their period count."""
    both = on_a.all(2)
    count = int(both.sum())
    if count == 0:
        return float("nan"), float("nan"), 0
    a_hat = float(sw[both].sum()) / (2.0 * count)
    c_hat = float(both_sw[both].sum()) / count
    return a_hat, c_hat, count


def summarise(values) -> dict:
    """Mean, SD (ddof=1), 5/50/95 percentiles and NaN count of a replicate array."""
    a = np.asarray(values, dtype=float)
    finite = a[np.isfinite(a)]
    q05, q50, q95 = np.quantile(finite, [0.05, 0.5, 0.95])
    return dict(mean=float(finite.mean()), sd=float(finite.std(ddof=1)),
                q05=float(q05), q50=float(q50), q95=float(q95),
                nan_count=int(np.sum(~np.isfinite(a))), n=int(len(a)))


def regret(cost_full: float, release: bool) -> float:
    """T46 per-group-period decision regret of release/stay against baseline 33/20."""
    base = float(BASELINE)
    return max(0.0, cost_full - base) if release else max(0.0, base - cost_full)


def invert_a_star(a_hat: float, grid: np.ndarray, vals: np.ndarray) -> float:
    """Invert the decreasing table a_star(rho) with linear extrapolation outside the grid."""
    if not np.isfinite(a_hat):
        return float("nan")
    out = float(np.interp(a_hat, vals[::-1], grid[::-1]))
    hi_slope = (vals[1] - vals[0]) / (grid[1] - grid[0])
    lo_slope = (vals[-1] - vals[-2]) / (grid[-1] - grid[-2])
    if a_hat > vals[0]:
        out = float(grid[0] + (a_hat - vals[0]) / hi_slope)
    elif a_hat < vals[-1]:
        out = float(grid[-1] + (a_hat - vals[-1]) / lo_slope)
    return out


def _sim_cell(dose: float, rho: float, plan: tuple, rng, lookup: tuple,
              threshold: float) -> dict:
    """One simulation cell: threshold decision, regret, measurement loss and apparent fiber."""
    m_periods, reps, groups = plan
    grid, vals = lookup
    theta_dose = F(str(dose))
    theta_rho = F(str(rho))
    exact = exact_cell(theta_dose, theta_rho)
    rho_hats, a_hats, c_hats, excess, u_app, v_app = [], [], [], [], [], []
    for _ in range(reps):
        on_a, sw, both_sw = simulate(dose, rho, groups, PERIODS, rng)
        a_hat, c_hat, _ = conditional_moments(on_a, sw, both_sw)
        a_hats.append(a_hat)
        c_hats.append(c_hat)
        rho_hats.append(invert_a_star(a_hat, grid, vals))
        fib = apparent_fiber(dose, a_hat, c_hat)
        u_app.append(fib["u"])
        v_app.append(fib["v"])
        excess.append(fib["excess"])
    rh = np.asarray(rho_hats)
    decision = rh < threshold
    cost_full = float(stationary_cost(WORLD_H, F(1), theta_rho))
    loss = m_periods * float(exact["welfare"])
    reg = float(np.mean([regret(cost_full, bool(d)) for d in decision]))
    return dict(
        dose=dose, true_rho=rho, M_group_periods=m_periods, groups=groups, replicates=reps,
        true_a_star=float(exact["a_star"]), a_star_hat=summarise(a_hats),
        c_star_hat=summarise(c_hats), rho_hat=summarise(rho_hats),
        sd_sqrt_m=float(np.nanstd(rh, ddof=1) * math.sqrt(m_periods)),
        p_release=float(decision.mean()), expected_regret=reg,
        measurement_loss=loss, total_loss=loss + reg,
        u_app_hat=summarise(u_app), v_app_hat=summarise(v_app),
        excess_hat=summarise(excess),
        infeasible_fraction=float(np.mean([not apparent_fiber(dose, a, c)["feasible"]
                                           for a, c in zip(a_hats, c_hats)])),
    )


def run_finite_sample(seed: int = SEED) -> list[dict]:
    """Fixed-seed confirmation over dose x rho x M cells with one PCG64 stream."""
    rng = np.random.default_rng(seed)
    threshold = float(rho_star_bracket()[0])
    lookups = {d: rho_lookup(d) for d in DOSE_SIM}
    plans = {m: (m, reps, m // PERIODS) for m, reps in DESIGN}
    return [_sim_cell(dose, rho, plans[m_periods], rng, lookups[dose], threshold)
            for (m_periods, _), dose, rho in product(DESIGN, DOSE_SIM, RHO_SIM)]


def main() -> None:
    """Write R66_T47_RESULTS.json (deterministic replay) and print the headline table."""
    cells = [_cell_json(exact_cell(d, r)) for d in DOSE_GRID for r in RHO_GRID]
    scans = [fine_scan(d) for d in DOSE_GRID]
    finite = run_finite_sample(SEED)
    result = dict(
        title="RITHM-2.11 R66-T47 positive-dose joint sensor under persistent shocks (world H)",
        seed=SEED, periods=PERIODS, design=[{"M": m, "replicates": r} for m, r in DESIGN],
        doses=DOSE_SIM, rhos=RHO_SIM, baseline_exact=str(BASELINE),
        rho_star=str(rho_star_bracket()[0]),
        exact_cells=cells, fine_scans=scans, finite_sample=finite,
    )
    OUT.write_text(json.dumps(result, indent=2, allow_nan=False) + "\n")
    for c in cells:
        print(f"d={c['dose']:>4} rho={F(c['rho']):.2f} C={c['cost_decimal']:.6f} "
              f"w={c['welfare_change_decimal']:+.5f} a*={c['a_star_decimal']:.5f} "
              f"u={c['u_app_decimal']:.4f} v={c['v_app_decimal']:.3f} "
              f"excess={c['excess_decimal']:+.3f} feas={c['fiber_feasible']} "
              f"c_cond={c['c_cond_delta_method']:.2f} c_k={c['c_k_delta_method']:.2f}")
    for row in finite:
        print(f"M={row['M_group_periods']:5d} d={row['dose']:.2f} rho={row['true_rho']:.2f} "
              f"sd*sqrtM={row['sd_sqrt_m']:.2f} P(rel)={row['p_release']:.3f} "
              f"regret={row['expected_regret']:.5f} loss={row['measurement_loss']:+.1f} "
              f"infeas={row['infeasible_fraction']:.3f} excess={row['excess_hat']['mean']:+.3f}")


if __name__ == "__main__":
    main()

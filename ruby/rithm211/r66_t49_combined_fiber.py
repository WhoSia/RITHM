"""RITHM-2.11 R66-T49 combined estimator when the fiber point (u, v) is unknown (synthetic, prereg).

Baseline (dose 0) time-links give rho (T46 plug-in) and the gate moments m1 = E[Q], m2 = E[Q^2];
dose-1 reset snapshots give u = E[1/Q]; a two-point gate law is solved in closed form and the
release decision uses C_full(rho; mu_hat). Worlds H (T45) and K (same m1, m2; on the T43 lower
curve). Prereg: RITHM_R66_T49_COMBINED_FIBER_PREREG_20261231.md. No empirical data.
Run: python ruby/rithm211/r66_t49_combined_fiber.py
"""
import json
import math
from fractions import Fraction as F
from pathlib import Path

import numpy as np

from r66_t46_finite_persistence import BASELINE, COST, QB, S, WORLD_H, rho_star_bracket, stationary_cost

WORLD_K = [(F(1, 5), F(3, 7)), (F(11, 20), F(4, 7))]
WORLDS = {"H": WORLD_H, "K": WORLD_K}
RHO_SIM = {"H": (0.0, 0.25, 0.5, 0.9), "K": (0.0, 0.5)}
DESIGN = [(2000, 600), (10000, 300)]
RESETS = (200, 2000, 20000)
PERIODS = 40
SEED = 20261231
OUT = Path(__file__).resolve().parent / "R66_T49_RESULTS.json"
S_F, QB_F, BASE_F = float(S), float(QB), float(BASELINE)


def moments(world):
    """Exact (m1, m2, u, v) of a gate law [(q, w), ...]."""
    return (sum(w * q for q, w in world), sum(w * q * q for q, w in world),
            sum(w / q for q, w in world), sum(w / (q * q) for q, w in world))


def invert_exact(m1, m2, u):
    """Closed-form two-point law from (m1, m2, u) in exact arithmetic (perfect-square case)."""
    s_sum = (u * m2 - m1) / (u * m1 - 1)
    prod = m1 * s_sum - m2
    disc = s_sum * s_sum - 4 * prod
    num, den = disc.numerator, disc.denominator
    rn, rd = math.isqrt(num), math.isqrt(den)
    if rn * rn != num or rd * rd != den:
        raise ValueError("discriminant is not a rational square")
    r = F(rn, rd)
    q1, q2 = (s_sum - r) / 2, (s_sum + r) / 2
    w = (q2 - m1) / (q2 - q1)
    return [(q1, w), (q2, 1 - w)]


def invert_float(m1, m2, u):
    """Float closed form with the preregistered projection; returns (qs, ws, projected)."""
    den = u * m1 - 1
    if not np.isfinite(den) or den <= 0:
        return np.array([min(max(m1, S_F), 1.0)]), np.array([1.0]), True
    s_sum = (u * m2 - m1) / den
    prod = m1 * s_sum - m2
    disc = s_sum * s_sum - 4 * prod
    if prod <= 0 or disc < 0:
        return np.array([min(max(m1, S_F), 1.0)]), np.array([1.0]), True
    r = math.sqrt(disc)
    q1, q2 = (s_sum - r) / 2, (s_sum + r) / 2
    c1, c2 = min(max(q1, S_F), 1.0), min(max(q2, S_F), 1.0)
    projected = (c1 != q1) or (c2 != q2)
    if c2 - c1 <= 1e-12:
        return np.array([c1]), np.array([1.0]), True
    w = (c2 - m1) / (c2 - c1)
    if w < 0 or w > 1:
        projected = True
        w = min(max(w, 0.0), 1.0)
    return np.array([c1, c2]), np.array([w, 1 - w]), projected


def full_cost_float(qs, ws, rho):
    """Stationary full-release (dose 1) cost of the (n, z) chain in float64; mirrors T46."""
    k = len(qs)
    a = S_F / qs
    b = S_F / QB_F
    P = np.zeros((3 * k, 3 * k))
    for n in range(3):
        for z in range(k):
            probs = [a[z]] * n + [b] * (2 - n)
            for sw in ((0, 0), (0, 1), (1, 0), (1, 1)):
                p = 1.0
                for x, kk in zip(probs, sw):
                    p *= x if kk else 1 - x
                nxt = sum((0 if kk else 1) if i < n else (1 if kk else 0) for i, kk in enumerate(sw))
                for zz in range(k):
                    P[n * k + z, nxt * k + zz] += p * ((1 - rho) * ws[zz] + (rho if z == zz else 0))
    A = P.T - np.eye(3 * k)
    A[-1, :] = 1.0
    rhs = np.zeros(3 * k)
    rhs[-1] = 1.0
    pi = np.linalg.solve(A, rhs)
    return float(sum(pi[n * k + z] * float(COST[n]) for n in range(3) for z in range(k)))


def simulate_baseline(qs, ws, rho, groups, periods, rng):
    """Baseline trajectories for a general gate law (same steps as T46 simulate)."""
    route_a = rng.random((groups, 2)) < 0.5
    z = rng.choice(len(qs), size=groups, p=ws)
    q = qs[z]
    on_a = np.zeros((groups, periods + 2, 2), dtype=bool)
    gate = np.zeros((groups, periods + 2, 2), dtype=bool)
    for t in range(periods + 2):
        on_a[:, t] = route_a
        sw = rng.random((groups, 2)) < S_F
        p_gate = np.where(route_a, q[:, None] - S_F, QB_F - S_F)
        gate[:, t] = (~sw) & (rng.random((groups, 2)) < p_gate / (1 - S_F))
        route_a = route_a ^ sw
        stay = rng.random(groups) < rho
        redraw = rng.choice(len(qs), size=groups, p=ws)
        z = np.where(stay, z, redraw)
        q = qs[z]
    return on_a, gate


def baseline_estimates(on_a, gate, periods):
    """(m1_hat, m2_hat, rho_hat) from baseline trajectories; rho_hat is the T46 plug-in."""
    oa, gt = on_a[:, :periods, :], gate[:, :periods, :]
    m1 = gt[oa].mean() + S_F
    both = oa.all(2)
    r0 = gt[:, :, 0][both].astype(float)
    r1 = gt[:, :, 1][both].astype(float)
    m2 = (r0 * r1).mean() + 2 * S_F * m1 - S_F ** 2
    v_hat = (r0 * r1).mean() - r0.mean() * r1.mean() if len(r0) > 1 else np.nan
    keep = oa & on_a[:, 1:periods + 1, :] & on_a[:, 2:periods + 2, :]
    g0 = gt[keep].astype(float)
    g1 = gate[:, 1:periods + 1, :][keep].astype(float)
    l_hat = (g0 * g1).mean() - g0.mean() * g1.mean() if len(g0) > 1 else np.nan
    rho = (1 - S_F) ** 2 * l_hat / v_hat if v_hat > 0 else np.nan
    return m1, m2, rho


def reset_u(qs, ws, n, rng):
    """u_hat from n dose-1 reset snapshots (two actors on A, Q ~ mu fresh, switch w.p. s/Q)."""
    q = qs[rng.choice(len(qs), size=n, p=ws)]
    k = (rng.random((n, 2)) < (S_F / q)[:, None]).sum()
    return k / (2 * n) / S_F


def summarise(values):
    a = np.asarray(values, dtype=float)
    f = a[np.isfinite(a)]
    return {"mean": float(f.mean()), "sd": float(f.std(ddof=1)), "n": int(len(a)),
            "nan_fraction": float(np.mean(~np.isfinite(a)))}


def exact_summary():
    rho_star = rho_star_bracket()[0]
    out = {"rho_star_H": float(rho_star), "worlds": {}}
    for name, world in WORLDS.items():
        m1, m2, u, v = moments(world)
        lo = (19 * u * u - 80 * u + 100) / 3
        hi = (-2 * u * u + 61 * u - 128) / 3
        grid = [stationary_cost(world, 1, F(i, 20)) for i in range(20)]
        out["worlds"][name] = {
            "law": [[str(q), str(w)] for q, w in world],
            "m1": str(m1), "m2": str(m2), "u": str(u), "v": str(v),
            "fiber_lower": str(lo), "fiber_upper": str(hi),
            "inverted": [[str(q), str(w)] for q, w in invert_exact(m1, m2, u)],
            "C_full": {str(F(i, 20)): str(c) for i, c in enumerate(grid)},
            "release_right_on_grid": [i for i, c in enumerate(grid) if c < BASELINE],
        }
    return out


def run_finite_sample(seed=SEED):
    rng = np.random.default_rng(seed)
    rho_star = float(rho_star_bracket()[0])
    cells = []
    for name, world in WORLDS.items():
        qs = np.array([float(q) for q, _ in world])
        ws = np.array([float(w) for _, w in world])
        for m_periods, reps in DESIGN:
            groups = m_periods // PERIODS
            for rho in RHO_SIM[name]:
                true_cost = float(stationary_cost(world, 1, F(str(rho))))
                miss = abs(true_cost - BASE_F)
                right_release = true_cost < BASE_F
                rho_hats, rel0 = [], []
                rel1 = {n: [] for n in RESETS}
                proj = {n: [] for n in RESETS}
                for _ in range(reps):
                    m1, m2, rho_hat = baseline_estimates(
                        *simulate_baseline(qs, ws, rho, groups, PERIODS, rng), PERIODS)
                    rho_hats.append(rho_hat)
                    rel0.append(bool(np.isfinite(rho_hat) and rho_hat < rho_star))
                    for n in RESETS:
                        u_hat = reset_u(qs, ws, n, rng)
                        q_hat, w_hat, pr = invert_float(m1, m2, u_hat)
                        proj[n].append(pr)
                        if not np.isfinite(rho_hat):
                            rel1[n].append(False)
                            continue
                        c_hat = full_cost_float(q_hat, w_hat, min(max(rho_hat, 0.0), 0.999))
                        rel1[n].append(c_hat < BASE_F)

                def score(rel):
                    p = float(np.mean(rel))
                    wrong = (1 - p) if right_release else p
                    return {"p_release": p, "p_wrong": wrong, "regret": wrong * miss}

                cells.append({
                    "world": name, "rho": rho, "M": m_periods, "reps": reps,
                    "C_full_true": true_cost, "release_is_right": right_release,
                    "rho_hat": summarise(rho_hats),
                    "rho_sd_sqrtM": summarise(rho_hats)["sd"] * math.sqrt(m_periods),
                    "E0": score(rel0),
                    "E1": {str(n): dict(score(rel1[n]), projected=float(np.mean(proj[n])))
                           for n in RESETS},
                })
    return cells


def main():
    result = {"seed": SEED, "design": {"M_reps": DESIGN, "resets": RESETS, "periods": PERIODS},
              "exact": exact_summary(), "cells": run_finite_sample()}
    OUT.write_text(json.dumps(result, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    for c in result["cells"]:
        e1 = " ".join(f"n{n}:{c['E1'][str(n)]['p_release']:.3f}/{c['E1'][str(n)]['projected']:.2f}"
                      for n in RESETS)
        print(f"{c['world']} M={c['M']} rho={c['rho']} sd*sqrtM={c['rho_sd_sqrtM']:.2f} "
              f"E0 rel={c['E0']['p_release']:.3f} reg={c['E0']['regret']:.5f} | E1 {e1}")


if __name__ == "__main__":
    main()

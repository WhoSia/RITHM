"""RITHM-2.11 R66-T48 lag-1 stay-then-switch time-link sensor at a positive dose (synthetic).

World H of T45/T46/T47: two actors, route-A gate Q in {1/10, 1/2} with weights {1/4, 3/4},
route-B gate 3/10, baseline switch s=1/10, baseline stationary cost 33/20. The common shock z
persists with probability rho. At a positive dose d the natural trajectory observes the switch
count K_t in {0, 1, 2}; u_t = K_t/2 and n_t is the number of actors on route A at period t.

T47's level sensor is a_star(d, rho) = E[u_t | n_t = 2]. This module adds the lag-1 time-link
moment c1(d, rho) = E[u_t | n_{t-1} = 2, K_{t-1} = 0] (both on route A at t-1, neither switched)
and computes the exact long-run covariance of the centered moment vector (h1, h2) on a 12-state
augmented chain (n_t, z_t, kprev) by the Poisson equation in exact Fractions, giving the
delta-method per-group-period precision c = SD(rho_hat)*sqrt(M) of the optimal-weight two-moment
estimator. A fixed-seed numpy confirmation (PCG64, seed 20261229) runs the grid GMM estimator.

Run: python ruby/rithm211/r66_t48_time_link_sensor.py
"""
from __future__ import annotations

import json
import math
from fractions import Fraction as F
from itertools import product
from pathlib import Path

import numpy as np

from r66_t46_finite_persistence import BASELINE, WORLD_H, rho_star_bracket, stationary_cost
from r66_t47_positive_dose_sensor import (
    DOSE_GRID, DOSE_SIM, PERIODS, RHO_GRID, RHO_SIM, exact_cell as t47_exact_cell,
    simulate, summarise, switch_plans,
)

STATES = [(n, z) for n in range(3) for z in range(2)]
N24 = 24
SEED = 20261229
DESIGN = [(2000, 1500), (10000, 800)]
THETA_STEPS = 400
OUT = Path(__file__).resolve().parent / "R66_T48_RESULTS.json"


def aug_tables(dose: F, rho: F) -> tuple:
    """24-state (n_t, z_t, kprev) chain: P, dP/drho and mass-weighted moment tables."""
    P = [[F(0)] * N24 for _ in range(N24)]
    dP = [[F(0)] * N24 for _ in range(N24)]
    keys = ("m2", "Au", "Au2", "m1", "Cu", "Cu2", "AC")
    T = {k: [[F(0)] * N24 for _ in range(N24)] for k in keys}
    for (si, z, nxt, K, p), zz in product(switch_plans(dose), range(2)):
        kz = (1 - rho) * WORLD_H[zz][1] + (rho if z == zz else 0)
        dkz = (1 if z == zz else 0) - WORLD_H[zz][1]
        sp = 2 * nxt + zz
        n = STATES[si][0]
        v = F(K, 2) if n == 2 else F(0)
        knew = (1 + K) if n == 2 else 0
        for kprev in range(4):
            i = si * 4 + kprev
            j = sp * 4 + knew
            mass = p * kz
            P[i][j] += mass
            dP[i][j] += p * dkz
            if n == 2:
                T["m2"][i][j] += mass
                T["Au"][i][j] += mass * v
                T["Au2"][i][j] += mass * v * v
            if kprev == 1:
                T["m1"][i][j] += mass
                T["Cu"][i][j] += mass * v
                T["Cu2"][i][j] += mass * v * v
                if n == 2:
                    T["AC"][i][j] += mass * v * v
    return P, dP, T


def reachable(P: list) -> list:
    """Reachable states of a transition matrix (transient states carry no stationary mass)."""
    size = len(P)
    inc = [sum(P[i][j] for i in range(size)) for j in range(size)]
    R = {j for j in range(size) if inc[j] > 0}
    changed = True
    while changed:
        changed = False
        for i in list(R):
            for j in range(size):
                if P[i][j] > 0 and j not in R:
                    R.add(j)
                    changed = True
    return sorted(R)


def solve_linear(A: list, b: list) -> list:
    """Exact Gaussian elimination with partial pivoting."""
    size = len(A)
    M = [row[:] + [b[i]] for i, row in enumerate(A)]
    for i in range(size):
        piv = next(j for j in range(i, size) if M[j][i] != 0)
        M[i], M[piv] = M[piv], M[i]
        v = M[i][i]
        M[i] = [x / v for x in M[i]]
        for j in range(size):
            if j != i and M[j][i] != 0:
                f = M[j][i]
                M[j] = [x - f * y for x, y in zip(M[j], M[i])]
    return [row[-1] for row in M]


def stationary(P: list) -> list:
    """Exact stationary distribution of a (restricted) chain."""
    size = len(P)
    A = [[P[j][i] - (1 if i == j else 0) for j in range(size)] for i in range(size)]
    A[-1] = [F(1)] * size
    b = [F(0)] * size
    b[-1] = F(1)
    return solve_linear(A, b)


def exact_t48(dose: F, rho: F) -> dict:
    """Exact lag moment c1, its derivative, long-run covariance and delta-method precisions."""
    P, dP, T = aug_tables(dose, rho)
    R = reachable(P)
    n = len(R)

    def rr(M):
        return [[M[R[a]][R[b]] for b in range(n)] for a in range(n)]

    Pr, dPr = rr(P), rr(dP)
    Tr = {k: rr(v) for k, v in T.items()}
    pi = stationary(Pr)
    At = [[(1 if a == b else 0) - Pr[b][a] for b in range(n)] for a in range(n)]
    At[-1] = [F(1)] * n
    rhs = [sum(pi[k] * dPr[k][b] for k in range(n)) for b in range(n)]
    rhs[-1] = F(0)
    dpi = solve_linear(At, rhs)

    def total(tab, vec):
        return sum(vec[a] * tab[a][b] for a in range(n) for b in range(n))

    mu = {k: total(Tr[k], pi) for k in Tr}
    dmu = {k: total(Tr[k], dpi) for k in Tr}
    pi2 = mu["m2"]
    p1 = mu["m1"]
    a_star = mu["Au"] / pi2
    da_star = (dmu["Au"] * pi2 - mu["Au"] * dmu["m2"]) / pi2 ** 2
    c1 = mu["Cu"] / p1
    dc1 = (dmu["Cu"] * p1 - mu["Cu"] * dmu["m1"]) / p1 ** 2

    def cond(tab, a, b):
        return tab[a][b] / Pr[a][b] if Pr[a][b] != 0 else F(0)

    mh1 = [[cond(Tr["Au"], a, b) - a_star * cond(Tr["m2"], a, b) for b in range(n)] for a in range(n)]
    mh2 = [[cond(Tr["Cu"], a, b) - c1 * cond(Tr["m1"], a, b) for b in range(n)] for a in range(n)]
    sq1 = [[cond(Tr["Au2"], a, b) - 2 * a_star * cond(Tr["Au"], a, b)
            + a_star ** 2 * cond(Tr["m2"], a, b) for b in range(n)] for a in range(n)]
    sq2 = [[cond(Tr["Cu2"], a, b) - 2 * c1 * cond(Tr["Cu"], a, b)
            + c1 ** 2 * cond(Tr["m1"], a, b) for b in range(n)] for a in range(n)]
    cr = [[cond(Tr["AC"], a, b) - a_star * cond(Tr["Cu"], a, b) - c1 * cond(Tr["Cu"], a, b)
           + a_star * c1 * cond(Tr["m1"], a, b) for b in range(n)] for a in range(n)]
    conds = [mh1, mh2]
    sqs = [sq1, sq2]
    h = []
    for idx in range(2):
        m = conds[idx]
        bvec = [sum(Pr[a][b] * m[a][b] for b in range(n)) for a in range(n)]
        A = [[(1 if a == b else 0) - Pr[a][b] for b in range(n)] for a in range(n)]
        A[-1] = [F(1)] * n
        h.append(solve_linear(A, bvec[:n - 1] + [F(0)]))

    def omega(i, j):
        tot = F(0)
        for a in range(n):
            for b in range(n):
                if Pr[a][b] == 0:
                    continue
                mi, mj = conds[i][a][b], conds[j][a][b]
                second = sqs[i][a][b] if i == j else cr[a][b]
                cov = second - mi * mj
                zi = mi + h[i][b] - h[i][a]
                zj = mj + h[j][b] - h[j][a]
                tot += pi[a] * Pr[a][b] * (zi * zj + cov)
        return tot

    O11, O22, O12 = omega(0, 0), omega(1, 1), omega(0, 1)
    D1, D2 = pi2 * da_star, p1 * dc1
    det = O11 * O22 - O12 * O12
    q = (O22 * D1 ** 2 - 2 * O12 * D1 * D2 + O11 * D2 ** 2) / det
    c_A = math.sqrt(float(O11)) / abs(float(D1))
    c_C = math.sqrt(float(O22)) / abs(float(D2))
    c_J = math.sqrt(float(1 / q))
    corr = float(O12) / math.sqrt(float(O11) * float(O22))
    return dict(
        dose=dose, rho=rho, states=n, pi2=pi2, p1=p1, a_star=a_star, da_star=da_star,
        c1=c1, dc1=dc1, O11=O11, O22=O22, O12=O12, D1=D1, D2=D2,
        c_A=c_A, c_C=c_C, c_joint=c_J, ratio=c_J / c_A, corr=corr,
    )


def _cell_json(cell: dict) -> dict:
    welfare = stationary_cost(WORLD_H, cell["dose"], cell["rho"]) - BASELINE
    return dict(
        welfare_change_exact=str(welfare), welfare_change_decimal=float(welfare),
        dose=str(cell["dose"]), rho=str(cell["rho"]), reachable_states=cell["states"],
        pi2_exact=str(cell["pi2"]), pi2_decimal=float(cell["pi2"]),
        p1_exact=str(cell["p1"]), p1_decimal=float(cell["p1"]),
        a_star_exact=str(cell["a_star"]), a_star_decimal=float(cell["a_star"]),
        da_star_exact=str(cell["da_star"]), da_star_decimal=float(cell["da_star"]),
        c1_exact=str(cell["c1"]), c1_decimal=float(cell["c1"]),
        dc1_exact=str(cell["dc1"]), dc1_decimal=float(cell["dc1"]),
        omega_exact=[str(cell["O11"]), str(cell["O12"]), str(cell["O22"])],
        D_exact=[str(cell["D1"]), str(cell["D2"])],
        c_A=cell["c_A"], c_C=cell["c_C"], c_joint=cell["c_joint"],
        ratio=cell["ratio"], corr=cell["corr"],
    )


def scan_laws(dose: F, steps: int = 200) -> dict:
    """Exact 200-step rho grid: boundary law, monotonicity and the gain ratio."""
    rows = []
    for i in range(steps):
        rho = F(i, steps)
        law = exact_t48(dose, rho)
        rows.append(law)
    zero = rows[0]
    above = rows[1:]
    ratios = [row["ratio"] for row in rows]
    return dict(
        dose=str(dose), steps=steps,
        c1_equals_a_star_at_zero=(zero["c1"] == zero["a_star"]),
        c1_below_a_star_above_zero=all(row["c1"] < row["a_star"] for row in above),
        dc1_negative_above_zero=all(row["dc1"] < 0 for row in above),
        min_gap_above_zero_decimal=min(float(row["a_star"] - row["c1"]) for row in above),
        ratio_decreasing=(all(b < a for a, b in zip(ratios, ratios[1:]))),
        ratio_at_zero=ratios[0], ratio_at_last=ratios[-1],
        linear_law_d1_ok=(all(row["c1"] == (2 - row["rho"]) / 5 for row in rows)
                          if dose == 1 else None),
    )


def build_theta_lookup(dose: F, steps: int = THETA_STEPS) -> tuple:
    """Float tables theta -> a_star(theta), c1(theta) for the grid GMM estimator."""
    thetas = [F(i * 9995, steps * 10000) for i in range(steps + 1)]
    a_vals, c_vals = [], []
    for th in thetas:
        law = exact_t48(dose, th)
        a_vals.append(float(law["a_star"]))
        c_vals.append(float(law["c1"]))
    return (np.array([float(t) for t in thetas]), np.array(a_vals), np.array(c_vals))


def sample_moments(on_a: np.ndarray, sw: np.ndarray) -> tuple:
    """p2, A (level), p1, C (lag) from a simulated natural trajectory."""
    both = on_a.all(2)
    K = sw.sum(2)
    p2 = float(both.mean())
    A = float((both * (K / 2.0)).mean())
    prev_stay = both[:, :-1] & (K[:, :-1] == 0)
    p1 = float(prev_stay.mean())
    C = float((prev_stay * (K[:, 1:] / 2.0)).mean())
    return p2, A, p1, C


def gmm_estimate(p2: float, A: float, p1: float, C: float, lookup: tuple,
                 W: tuple) -> tuple:
    """Grid GMM minimiser of g(theta)^T W g(theta) with one parabolic step.

    The parabola uses the minimiser and its two neighbours; when the minimiser sits on a grid
    boundary the three boundary-side points are used, so the estimate is NOT clamped to
    [0, 0.9995] (it may extrapolate below 0 or above the top of the grid, as T47's inversion).
    """
    thetas, a_tab, c_tab = lookup
    g1 = A - a_tab * p2
    g2 = C - c_tab * p1
    w11, w12, w22 = W
    obj = w11 * g1 * g1 + 2.0 * w12 * g1 * g2 + w22 * g2 * g2
    n = len(thetas)
    j = int(np.argmin(obj))
    center = 1 if j == 0 else (n - 2 if j == n - 1 else j)
    left, right = center - 1, center + 1
    den = obj[left] - 2.0 * obj[center] + obj[right]
    theta_hat = float(thetas[j])
    if den > 0:
        step = thetas[center + 1] - thetas[center]
        delta = 0.5 * step * (obj[left] - obj[right]) / den
        theta_hat = float(thetas[center] + delta)
    return theta_hat, float(obj[j])


def _sim_cell(dose: float, rho: float, m_periods: int, reps: int, rng, lookup: tuple,
              W: tuple, threshold: float) -> dict:
    """One simulation cell of the lag-augmented two-moment grid GMM estimator."""
    groups = m_periods // PERIODS
    theta_dose, theta_rho = F(str(dose)), F(str(rho))
    exact = exact_t48(theta_dose, theta_rho)
    cost_full = float(stationary_cost(WORLD_H, F(1), theta_rho))
    base = float(BASELINE)
    rho_hats, a_hats, c1_hats = [], [], []
    for _ in range(reps):
        on_a, sw, _ = simulate(dose, rho, groups, PERIODS, rng)
        p2, A, p1, C = sample_moments(on_a, sw)
        rho_hat, _ = gmm_estimate(p2, A, p1, C, lookup, W)
        rho_hats.append(rho_hat)
        a_hats.append(A / p2 if p2 > 0 else float("nan"))
        c1_hats.append(C / p1 if p1 > 0 else float("nan"))
    rh = np.asarray(rho_hats)
    decision = rh < threshold
    reg = float(np.mean([max(0.0, cost_full - base) if d else max(0.0, base - cost_full)
                         for d in decision]))
    welfare = stationary_cost(WORLD_H, theta_dose, theta_rho) - BASELINE
    loss = m_periods * float(welfare)
    return dict(
        welfare_change_decimal=float(welfare),
        dose=dose, true_rho=rho, M_group_periods=m_periods, groups=groups, replicates=reps,
        true_a_star=float(exact["a_star"]), true_c1=float(exact["c1"]),
        a_star_hat=summarise(a_hats), c1_hat=summarise(c1_hats),
        rho_hat=summarise(rho_hats), bias=float(rh.mean() - rho),
        sd=float(rh.std(ddof=1)), sd_sqrt_m=float(rh.std(ddof=1) * math.sqrt(m_periods)),
        p_release=float(decision.mean()), expected_regret=reg,
        measurement_loss=loss, total_loss=loss + reg,
        c_joint_exact=exact["c_joint"], ratio_sd_to_exact=float(rh.std(ddof=1) * math.sqrt(m_periods) / exact["c_joint"]),
        acceptance_rate=float(np.mean([0.001 <= h <= 0.998 for h in rho_hats])),
    )


def run_finite_sample(seed: int = SEED) -> list:
    """Fixed-seed confirmation over M x dose x rho with one PCG64 stream."""
    rng = np.random.default_rng(seed)
    threshold = float(rho_star_bracket()[0])
    lookups = {d: build_theta_lookup(F(str(d))) for d in DOSE_SIM}
    cells = []
    for m_periods, reps in DESIGN:
        for dose in DOSE_SIM:
            for rho in RHO_SIM:
                exact = exact_t48(F(str(dose)), F(str(rho)))
                w11, w22, w12 = float(exact["O11"]), float(exact["O22"]), float(exact["O12"])
                det = w11 * w22 - w12 * w12
                W = (w22 / det, -w12 / det, w11 / det)
                cells.append(_sim_cell(dose, rho, m_periods, reps, rng, lookups[dose], W, threshold))
    return cells


def predictions_summary(cells: list, scans: list, exact_cells: list, t47_cells: dict) -> dict:
    """Evaluate the pre-registered predictions P1-P7 against computed output.

    t47_cells maps (dose, rho) strings to T47 exact-cell dicts (c_k, c_cond, welfare).
    """
    by = {(c["dose"], c["rho"]): c for c in exact_cells}
    rhos = ("0", "1/4", "1/2", "3/4", "9/10")
    t47_k = {r: t47_cells[("1", r)]["c_k"] for r in rhos}
    large = [c for c in cells if c["M_group_periods"] == 10000]
    small = [c for c in cells if c["M_group_periods"] == 2000]

    p1 = all(s["c1_equals_a_star_at_zero"] and s["c1_below_a_star_above_zero"]
             and s["dc1_negative_above_zero"] for s in scans)
    p1 = p1 and all(s["linear_law_d1_ok"] in (None, True) for s in scans)

    p2_gain = all(c["c_joint"] < c["c_A"] for c in exact_cells)
    p2_ratio_dec = all(s["ratio_decreasing"] for s in scans)
    p2_ends = by[("1", "9/10")]["ratio"] <= 0.75 and by[("1/4", "0")]["ratio"] > 0.95
    p2_cc_above = all(c["c_C"] < c["c_A"] for c in exact_cells if F(c["rho"]) > 0)
    p2_cc_zero = all(c["c_C"] > c["c_A"] for c in exact_cells if F(c["rho"]) == 0)
    p2_failed_cc = [f"{c['dose']}@{c['rho']}" for c in exact_cells
                    if F(c["rho"]) > 0 and not c["c_C"] < c["c_A"]]
    p2 = p2_gain and p2_ratio_dec and p2_ends and p2_cc_above and p2_cc_zero

    p3_rank = all(by[("1", r)]["c_joint"] < by[("1/2", r)]["c_joint"] < by[("1/4", r)]["c_joint"]
                  for r in rhos)
    p3_low = all(t47_k[r] < by[("1/2", r)]["c_joint"] for r in ("0", "1/4", "1/2"))
    p3_high = all(t47_k[r] > by[("1/2", r)]["c_joint"] for r in ("3/4", "9/10"))
    p3 = p3_rank and p3_low and p3_high

    p4_large = all(abs(c["ratio_sd_to_exact"] - 1.0) <= 0.20 for c in large)
    p4_small = all(abs(c["ratio_sd_to_exact"] - 1.0) <= 0.25 for c in small if c["dose"] >= 0.5)
    p4_infl = all(c["ratio_sd_to_exact"] > 1.15 for c in small
                  if c["dose"] == 0.25 and c["true_rho"] >= 0.5)
    p4 = p4_large and p4_small and p4_infl

    p5_ok = all(abs(c["bias"]) < 0.03 for c in large if c["dose"] >= 0.5)
    p5_d14 = any(abs(c["bias"]) > 0.02 for c in large if c["dose"] == 0.25 and c["true_rho"] > 0)
    p5 = p5_ok and p5_d14

    c_t46 = 7.18
    m_match = (by[("1", "1/4")]["c_joint"] / c_t46) ** 2 * 10000.0
    matched = {str(r): m_match * by[("1", str(r))]["welfare_change_decimal"]
               for r in (F(1, 4), F(1, 2), F(9, 10))}
    sign_ok = all(c["welfare_change_decimal"] * t47_cells[(c["dose"], c["rho"])]["welfare"] > 0
                  for c in exact_cells)
    p6_signs = sign_ok and matched["1/2"] > 0 and matched["9/10"] > 0 and matched["1/4"] < 0
    p6_ratio = all(c["measurement_loss"] >= 100 * c["expected_regret"]
                   for c in large if c["welfare_change_decimal"] > 0)
    p6_match = 0.90 * 5020.0 < m_match < 0.95 * 5020.0
    p6 = p6_signs and p6_ratio and p6_match

    def wrong(c):
        # rho* = 0.3563...: below it release is correct, above it stay is correct
        return (1.0 - c["p_release"]) if c["true_rho"] < 0.3563378 else c["p_release"]

    p7_d1 = all(wrong(c) <= 0.10 for c in large
                if c["dose"] == 1 and c["true_rho"] in (0.25, 0.5))
    p7_d14 = all(wrong(c) > 0.15 for c in large
                 if c["dose"] == 0.25 and c["true_rho"] in (0.25, 0.5))
    p7_mono = True
    for m in (2000, 10000):
        for d in DOSE_SIM:
            block = sorted((c for c in cells if c["M_group_periods"] == m and c["dose"] == d),
                           key=lambda c: c["true_rho"])
            p7_mono = p7_mono and all(a["p_release"] >= b["p_release"] - 1e-12
                                      for a, b in zip(block, block[1:]))
    p7 = p7_d1 and p7_d14 and p7_mono

    return dict(
        P1=dict(passed=p1),
        P2=dict(passed=p2, gain_all=p2_gain, ratio_decreasing=p2_ratio_dec, endpoints=p2_ends,
                c_C_below_c_A_above_zero=p2_cc_above, c_C_above_c_A_at_zero=p2_cc_zero,
                c_C_failures_above_zero=p2_failed_cc),
        P3=dict(passed=p3, ranking=p3_rank, t47_ck1_below_at_low=p3_low,
                t47_ck1_above_at_high=p3_high),
        P4=dict(passed=p4, large_within_20pct=p4_large, small_dhalf_d1_within_25pct=p4_small,
                dquarter_inflated=p4_infl),
        P5=dict(passed=p5, large_dhalf_d1_bias=p5_ok, dquarter_bias=p5_d14),
        P6=dict(passed=p6, signs=p6_signs, loss_vs_regret=p6_ratio, match=p6_match,
                matched_precision_M_d1=m_match,
                matched_precision_cost=matched,
                matched_precision_M_reduction_vs_t47=1.0 - m_match / 5020.0),
        P7=dict(passed=p7, d1_le_10pct=p7_d1, dquarter_gt_15pct=p7_d14, monotone=p7_mono),
    )


def main() -> None:
    """Write R66_T48_RESULTS.json (deterministic replay) and print the headline table."""
    exact_cells = [_cell_json(exact_t48(d, r)) for d in DOSE_GRID for r in RHO_GRID]
    scans = [scan_laws(d) for d in DOSE_GRID]
    cells = run_finite_sample(SEED)
    t47_cells = {(str(d), str(r)): t47_exact_cell(d, r) for d in DOSE_GRID for r in RHO_GRID}
    preds = predictions_summary(cells, scans, exact_cells, t47_cells)
    result = dict(
        title="RITHM-2.11 R66-T48 lag-1 stay-then-switch time-link sensor at a positive dose (world H)",
        seed=SEED, periods=PERIODS, design=[{"M": m, "replicates": r} for m, r in DESIGN],
        doses=DOSE_SIM, rhos=RHO_SIM, baseline_exact=str(BASELINE),
        rho_star=str(rho_star_bracket()[0]), theta_grid_points=THETA_STEPS + 1,
        exact_cells=exact_cells, grid_scans=scans, finite_sample=cells, predictions=preds,
    )
    OUT.write_text(json.dumps(result, indent=2, allow_nan=False) + "\n")
    for c in exact_cells:
        print(f"d={c['dose']:>4} rho={c['rho']:>4} a*={c['a_star_decimal']:.6f} "
              f"c1={c['c1_decimal']:.6f} c_A={c['c_A']:.2f} c_C={c['c_C']:.2f} "
              f"c_J={c['c_joint']:.3f} ratio={c['ratio']:.4f} corr={c['corr']:+.3f}")
    for s in scans:
        print(f"scan d={s['dose']}: c1(0)==a*(0)={s['c1_equals_a_star_at_zero']} "
              f"below={s['c1_below_a_star_above_zero']} min_gap={s['min_gap_above_zero_decimal']:.6f} "
              f"ratio_decreasing={s['ratio_decreasing']}")
    print("predictions", preds)
    for c in cells:
        print(f"M={c['M_group_periods']:5d} d={c['dose']:.2f} rho={c['true_rho']:.2f} "
              f"sd*sqrtM={c['sd_sqrt_m']:.2f} (exact {c['c_joint_exact']:.2f}) "
              f"bias={c['bias']:+.4f} P(rel)={c['p_release']:.3f} "
              f"regret={c['expected_regret']:.5f} loss={c['measurement_loss']:+.1f}")


if __name__ == "__main__":
    main()

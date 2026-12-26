# RITHM-2.11 R66-T47 — Positive-Dose Joint Sensor Under Persistent Shocks & Measurement Cost

2026-12-26 KST. OPEN; synthetic theory, no participant data. Base `main` `17459647` (prereg),
parent T46 `RITHM_R66_T46_FINITE_PERSISTENCE_20261225.md`; T45/T43 fiber. Pre-registered
question, method and refutation rule: `RITHM_R66_T47_POSITIVE_DOSE_SENSOR_PREREG_20261226.md`
(committed before the confirmatory simulation). Evidence labels: FACT (exact rational),
COMPUTATIONAL (fixed-seed simulation), INFERENCE.

## A. Exact natural-trajectory law at a positive dose (FACT)

World H of T45/T46: two actors, route-A gate Q in {1/10, 1/2} with weights {1/4, 3/4}, route-B
gate 3/10, baseline switch s=1/10, baseline stationary cost 33/20 for every rho. At dose d the
route-A switch probability is a_z = S(q_z + d(1 - q_z))/q_z and the route-B switch probability is
b = S(QB + d(1 - QB))/QB. Conditioning on group-periods where both actors are on route A (n=2),
the natural-trajectory joint moments are a_star(d, rho) = sum_z pi(2,z) a_z / pi(2) and
c_star(d, rho) = sum_z pi(2,z) a_z^2 / pi(2) with the exact 6-state stationary law pi(n, z).

| d | rho | C_d(rho) | w = C_d - 33/20 | a_star | da_star/drho | excess v_app - h(u_app) |
|---|---:|---:|---:|---:|---:|---:|
| 1/4 | 0 | 618799/394600 | -0.081832 | 0.1750000 | -0.0141825 | 0 (feasible, u=4, v=28) |
| 1/4 | 1/4 | 1.581224 | -0.068776 | 0.1709316 | -0.0186774 | +0.505858 |
| 1/4 | 1/2 | 1.599667 | -0.050333 | 0.1654489 | -0.0257608 | +1.243433 |
| 1/4 | 3/4 | 1.627732 | -0.022268 | 0.1576370 | -0.0379259 | +2.405130 |
| 1/4 | 9/10 | 1.652935 | +0.002935 | 0.1511061 | -0.0499997 | +3.476247 |
| 1/2 | 0 | 33364/21595 | -0.105013 | 0.2500000 | -0.0528261 | 0 (feasible, u=4, v=28) |
| 1/2 | 1/4 | 1.577331 | -0.072669 | 0.2358537 | -0.0605989 | +0.902141 |
| 1/2 | 1/2 | 1.617817 | -0.032183 | 0.2195554 | -0.0701190 | +2.073845 |
| 1/2 | 3/4 | 1.669923 | +0.019923 | 0.2006040 | -0.0819292 | +3.614419 |
| 1/2 | 9/10 | 1.709021 | +0.059021 | 0.1876927 | -0.0904198 | +4.773690 |
| 1 | 0 | 15599/10010 | -0.091658 | 0.4000000 | -0.1692632 | 0 (feasible, u=4, v=28) |
| 1 | 1/4 | 6718087/4140910 | -0.027630 | 0.3585716 | -0.1625740 | +1.357273 |
| 1 | 1/2 | 334151/197990 | +0.037717 | 0.3185236 | -0.1581617 | +2.886852 |
| 1 | 3/4 | 17141/9770 | +0.104452 | 0.2793255 | -0.1557358 | +4.591058 |
| 1 | 9/10 | 509027/283550 | +0.145193 | 0.2560169 | -0.1551507 | +5.701570 |

Exact 200-step grid (rho = i/200, i = 0..199): a_star is strictly decreasing with da_star/drho < 0
for every dose; the T43 fiber is feasible only at rho = 0 (min excess above rho = 0 is 0.0085,
0.0159, 0.0254 at d = 1/4, 1/2, 1).

## B. Memoryless T43 inversion is exact at rho=0 and infeasible for every rho>0 (FACT)

Under fresh shocks (rho=0) the conditional joint moments invert exactly to the world-H fiber point
(u_app, v_app) = (4, 28) for every dose. Under persistence (rho > 0) the apparent T43 point
u_app = (10 a_star - 1 + d)/d, v_app = (100 c_star - (1-d)^2 - 2 d (1-d) u_app)/d^2 leaves the T43
fiber: v_app exceeds the upper curve h(u) at every grid rho > 0 (+0.51 to +5.70), and at high rho
the u bound also breaks (d=1, rho=9/10: u_app = 2.560 < 19/7; v_app = 10.722 > h = 5.020). T45
reset snapshots are blind to rho; the natural-trajectory positive-dose joint observation at any
d > 0 is not: as M -> infinity it rejects rho = 0 for every rho > 0.

## C. Exact per-group-period precision of the dose-d estimator (FACT)

Delta method from the exact long-run (Markov additive) variance of the conditional sensor
Y_t = 1{n_t = 2} ((sw_1 + sw_2)/2 - a_star) (Poisson equation on the 6-state chain, exact
Fractions); c = SD(rho_hat) * sqrt(M), smaller is better. Unconditional switch-count sensor K
uses K_t in {0, 1, 2} without conditioning.

| d | c_cond (rho = 0, 1/4, 1/2, 3/4, 9/10) | c_k (same rho grid) |
|---|---|---|
| 1/4 | 40.63 / 30.44 / 21.76 / 14.64 / 11.34 | 78.34 / 57.09 / 39.39 / 25.39 / 19.46 |
| 1/2 | 13.16 / 11.13 / 9.33 / 7.79 / 7.24 | 23.53 / 19.24 / 15.60 / 12.86 / 12.62 |
| 1 | 5.15 / 5.09 / 4.98 / 4.90 / 5.14 | 7.24 / 7.35 / 7.72 / 8.80 / 11.37 |

The d=1 conditional sensor is the most precise per group-period and sits below the T46 baseline
gate-link band (6.58-8.68, simulation-calibrated, dose 0); d=1/2 and d=1/4 are 1.4-8x noisier.
The conditional sensor beats the unconditional K sensor at every (d, rho); c_k(d=1) overtakes
c_cond(d=1/2) at rho = 3/4 and 9/10 because the long-run variance of the unconditional count
grows with rho.

## D. Measurement cost priced in the same welfare units (FACT + COMPUTATIONAL)

Running the probe at dose d for M group-periods changes baseline welfare by M * w_d(rho),
w_d(rho) = C_d(rho) - 33/20. Matching the T46 N = 10000 baseline precision at rho = 1/4 (c_A =
7.18) needs M = (5.09/7.18)^2 * 10000 = 5020 dose-1 group-periods, which costs -139 at rho = 1/4,
+189 at rho = 1/2 and +729 at rho = 9/10; the baseline time-link sensor pays 0. At M = 10000 the
dose-1 measurement loss is -276 (rho = 1/4), +377 (rho = 1/2), +1452 (rho = 9/10) against a
post-decision expected regret of at most 0.00024 per group-period (simulation, Table E).

At d = 1 the per-period measurement change equals the release regret itself (w = C(1, rho) - 33/20
= +-EVPI), so a dose-1 probe is a blind release for M periods. Partial doses are less precise
(c_cond 7.24-40.63) but are often welfare-improving (w < 0 up to rho = 3/4 at d = 1/4 and up to
rho = 1/2 at d = 1/2); there the probe is itself a partial-release intervention (T45 grid best
doses .63/.24/.09/.06), not a neutral measurement. Read-out: the combined-sensor design should
take rho from the free baseline gate links (T46), take the fiber point from reset snapshots only
when (u, v) is unknown (T43/T45), and use a positive-dose natural-trajectory joint observation as
a falsification test of rho = 0 (Section B), not as a cheaper precision purchase.

## E. Confirmatory simulation and pre-registered predictions (COMPUTATIONAL)

Design (preregistered): T = 40 periods, M in {2000, 10000} group-periods, d in {1/4, 1/2, 1},
rho in {0, 1/4, 1/2, 9/10}, replicates 1500 / 800, seed 20261228, numpy PCG64, one stream.
Estimator: a_hat over both-on-A periods, rho_hat = a_star_d^{-1}(a_hat) (2001-point table,
linear extrapolation outside [0, 0.9995], no clamping); release iff rho_hat < rho*.

| M | d | rho | SD*sqrt(M) | c_cond exact | P(release) | regret | measurement loss | mean excess |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2000 | 1/4 | 1/4 | 30.72 | 30.44 | .569 | .01190 | -137.6 | +0.384 |
| 2000 | 1/4 | 1/2 | 26.53 | 21.76 | .415 | .01564 | -100.7 | +1.266 |
| 2000 | 1/4 | 9/10 | 18.15 | 11.34 | .107 | .01558 | +5.9 | +3.220 |
| 2000 | 1/2 | 1/2 | 10.00 | 9.33 | .293 | .01104 | -64.4 | +2.021 |
| 2000 | 1/2 | 9/10 | 7.81 | 7.24 | .009 | .00136 | +118.0 | +4.356 |
| 2000 | 1 | 1/4 | 5.06 | 5.09 | .843 | .00435 | -55.3 | +1.334 |
| 2000 | 1 | 1/2 | 5.02 | 4.98 | .129 | .00485 | +75.4 | +2.730 |
| 2000 | 1 | 9/10 | 5.12 | 5.14 | .000 | .00000 | +290.4 | +5.578 |
| 10000 | 1/4 | 1/4 | 29.78 | 30.44 | .665 | .00926 | -687.8 | +0.786 |
| 10000 | 1/4 | 1/2 | 24.98 | 21.76 | .309 | .01164 | -503.3 | +1.120 |
| 10000 | 1/4 | 9/10 | 12.38 | 11.34 | .001 | .00018 | +29.4 | +3.112 |
| 10000 | 1/2 | 1/2 | 9.36 | 9.33 | .095 | .00358 | -321.8 | +1.990 |
| 10000 | 1/2 | 9/10 | 7.25 | 7.24 | .000 | .00000 | +590.2 | +4.609 |
| 10000 | 1 | 1/4 | 4.86 | 5.09 | .991 | .00024 | -276.3 | +1.317 |
| 10000 | 1 | 1/2 | 5.05 | 4.98 | .006 | .00024 | +377.2 | +2.792 |
| 10000 | 1 | 9/10 | 4.83 | 5.14 | .000 | .00000 | +1451.9 | +5.510 |

At M = 10000 the d=1 sensor has bias -0.0066 / -0.0127 / -0.0226 at rho = 1/4, 1/2, 9/10
(|bias| < 0.03 for d in {1/2, 1}); d=1/4 shows nonlinearity bias -0.040 to -0.059. P(release) is
nonincreasing in rho in every (d, M) block. Apparent fiber: mean excess is positive in every
rho > 0 cell; at rho = 0 it is +0.045 / -0.065 / -0.189 (d = 1, 1/2, 1/4) around the exact 0;
infeasible fraction at M = 10000 is 0.953-1.000 at d=1 (rho>0) versus 0.949-0.973 at rho = 0
(the world-H point sits on the fiber corner, so corner noise alone gives ~93-97% "infeasible").

Pre-registered predictions checked:

- P1 (delta method) PASS. M = 10000: every cell within -9.0%..+14.8% of c_cond; M = 2000:
  d in {1/2, 1} within -2.5%..+7.9%, d=1/4 at rho=1/2 and 9/10 above c_cond by +21.9% and +60.1%.
- P2 (bias) PASS. |bias| < 0.03 for d in {1/2, 1}; d=1/4 |bias| > 0.02 at all rho > 0 cells.
- P3 (decision) PASS. M = 10000 wrong-decision 0.9% (d=1, rho=1/4) and 0.6% (d=1, rho=1/2);
  33.5% and 69.1% at d=1/4; P(release) nonincreasing in rho everywhere.
- P4 (apparent fiber) PASS. Exact (4, 28) at rho=0, excess > 0 at all rho > 0 (200-step grid);
  simulated mean excess within -4.0%..-3.3% of exact for d in {1/2, 1} at rho in {1/2, 9/10} and
  within +-0.19 of 0 at rho=0.
- P5 (cost) PASS. Exact sign pattern of w_d; at M = 10000 every w > 0 cell has measurement loss
  >= 100x expected regret (29.4 to 1451.9 versus <= 0.00024), loss 1451.9 >= 1000 at
  (d=1, rho=9/10); matching T46 N=10000 precision at rho=1/4 needs 5020 dose-1 group-periods
  (-139 / +189 / +729 at rho=1/4, 1/2, 9/10).
- P6 (exact monotonicity) PASS. a_star strictly decreasing, da_star < 0, feasible only at rho=0.
- P7 (efficiency ranking) PARTIALLY REFUTED. c_cond(1) < c_k(1) at every grid rho (5.15 < 7.24,
  5.09 < 7.35, 4.98 < 7.72, 4.90 < 8.80, 5.14 < 11.37) and c_cond(1) below the 6.58-8.68 baseline
  band; but c_k(1) < c_cond(1/2) holds only at rho in {0, 1/4, 1/2} (7.24 < 13.16; 7.35 < 11.13;
  7.72 < 9.33) and reverses at rho = 3/4 (8.80 > 7.79) and 9/10 (11.37 > 7.24).

## F. Scope and non-claims

Synthetic only; world H only; binary release decision {0, 1} as in T46; conditional sensor uses the
n = 2 periods only (pi(2) = 0.225-0.301 per period); exact delta-method precision uses the infinite-T
long-run variance (finite T = 40 adds at most a few % at M >= 10000); T46 baseline 6.58-8.68 is
quoted from its simulation (different estimator class, not re-simulated here); monotonicity is a
200-step exact grid check, not a symbolic proof; rho_hat uses linear extrapolation outside
[0, 0.9995]; rho = 1 excluded; response drift, learning and adaptive dosing are not modeled; no
Ruby mirror (absent Ruby environment) so the 2.11 Ruby mainline is unchanged; no empirical data;
not a theorem-level result. 2.11 remains OPEN and all scientific HOLDs remain.

## G. Paper angles

1. Persistence falsification from positive-dose joint snapshots: reset snapshots cannot identify
   rho (T45), baseline time-links identify it only with 10^4-10^5 group-periods (T46), and a
   positive-dose natural-trajectory joint law leaves the fresh-shock moment fiber for every rho>0
   (exact excess v_app - h(u_app) > 0, sign known). One positive-dose regime thus both detects
   persistence and makes memoryless fiber inversion infeasible; "the same sensor that prices a
   policy tests the no-persistence null".
2. Cost-priced measurement under partial identification: the free baseline link sensor dominates
   full-dose measurement (measurement loss equals +-EVPI per period); partial-dose probing is
   indistinguishable from partial-release policy. Connects to the 2.11 charter question of which
   observable quantities are cost-effective for policy selection; Stoye/Manski more-data vs
   better-data framing is prior art, candidate contribution is the recurrent congestion welfare
   objective and exact cost comparison, not novelty clearance.
3. Exact Markov-additive long-run variance for conditional moments of a recurrent two-actor chain
   (Poisson equation in exact Fractions) as a reusable precision certificate for trajectory
   estimators in this family.

## H. Reproduction

```
python ruby/rithm211/r66_t47_positive_dose_sensor.py
python -m unittest discover -s ruby/rithm211 -p 'test_r66_t47_positive_dose_sensor.py' -v
```
Outputs: `R66_T47_RESULTS.json` (sha256 51f64300919ef94a1e2425c0e47180170cba96a227468cf9cd5032c63bd15e7b,
byte-identical across two runs), 7 tests pass, `TEST_RECEIPT_T47.txt`.

## I. Next T47 steps

1. Time-link (lag) information at a positive dose, combined with the level moment, for a single
   trajectory estimator; adaptive dose selection with measurement cost.
2. Response drift / learning after release (T46 next step 2) and the T45 finite-action continuum
   certificate.
3. Independent empirical data (memo Step 2 source card and prereg) remains the binding gate.
4. Combined estimator when the fiber point (u, v) is unknown: baseline time-links for rho plus
   reset snapshots for (u, v), priced together.

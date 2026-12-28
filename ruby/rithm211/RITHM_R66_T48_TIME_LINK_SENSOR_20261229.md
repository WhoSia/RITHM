# RITHM-2.11 R66-T48 — Lag-1 Stay-Then-Switch Time-Link Sensor at a Positive Dose

2026-12-29 KST. OPEN; synthetic theory, no participant data. Base `main` `2f3ef2e` (prereg),
parent T47 `RITHM_R66_T47_POSITIVE_DOSE_SENSOR_20261226.md`; T46/T45/T43 fiber. Pre-registered
question, method and refutation rule: `RITHM_R66_T48_TIME_LINK_SENSOR_PREREG_20261229.md`
(committed before the confirmatory simulation). Evidence labels: FACT (exact rational),
COMPUTATIONAL (fixed-seed simulation), INFERENCE.

## A. The lag-1 stay-then-switch moment (FACT)

World H of T45/T46/T47: two actors, route-A gate Q in {1/10, 1/2} with weights {1/4, 3/4},
route-B gate 3/10, baseline switch s=1/10, baseline stationary cost 33/20 for every rho; the common
shock z persists with probability rho. At dose d the natural trajectory observes the switch count
K_t in {0, 1, 2}; u_t = K_t/2, n_t = number of actors on route A at period t. T47's level sensor
is a_star(d, rho) = E[u_t | n_t = 2]. The lag-1 time-link conditions on the previous period:

  c1(d, rho) = E[u_t | n_{t-1} = 2, K_{t-1} = 0].

| d | rho | a_star | c1 | dc1/drho |
|---|---:|---:|---:|---:|
| 1/4 | 0 | 0.175000 | 0.175000 | -0.016894 |
| 1/4 | 1/4 | 0.170932 | 0.170034 | -0.023241 |
| 1/4 | 1/2 | 0.165449 | 0.163109 | -0.032875 |
| 1/4 | 3/4 | 0.157637 | 0.153097 | -0.048611 |
| 1/4 | 9/10 | 0.151106 | 0.144762 | -0.063449 |
| 1/2 | 0 | 0.250000 | 0.250000 | -0.065823 |
| 1/2 | 1/4 | 0.235854 | 0.232115 | -0.077480 |
| 1/2 | 1/2 | 0.219555 | 0.211142 | -0.090555 |
| 1/2 | 3/4 | 0.200604 | 0.186703 | -0.105241 |
| 1/2 | 9/10 | 0.187693 | 0.170200 | -0.114915 |
| 1 | 0 | 0.400000 | 0.400000 | -0.200000 |
| 1 | 1/4 | 0.358572 | 0.350000 | -0.200000 |
| 1 | 1/2 | 0.318524 | 0.300000 | -0.200000 |
| 1 | 3/4 | 0.279325 | 0.250000 | -0.200000 |
| 1 | 9/10 | 0.256017 | 0.220000 | -0.200000 |

Exact 200-step grid (rho = i/200, i = 0..199): c1(d, 0) = a_star(d, 0) exactly for every dose
(0.175 / 0.250 / 0.400 — fresh shocks make the previous stay uninformative); c1(d, rho) < a_star(d,
rho) at every rho > 0 (min gap 0.000014 / 0.000065 / 0.000154 at d = 1/4, 1/2, 1); dc1/drho < 0 on
the grid. At d = 1 the lag moment is exactly linear: c1(1, rho) = (2 - rho)/5, dc1 = -1/5. So the
lag moment is a separate signal: persistence lowers the switch rate right after a both-on-A stay.

## B. Exact per-group-period precision of the two-moment estimator (FACT)

Augmented chain (n_t, z_t, kprev) with kprev recording whether n_{t-1} = 2 and which K_{t-1}
produced n_t = 2 - K_{t-1}: 24 states, 12 reachable for every (d, rho). Centered emissions
h1_t = (K_t/2 - a_star) 1{n_t=2} (T47 sensor) and h2_t = (K_t/2 - c1) 1{kprev = 1}; long-run
covariance Omega of (h1, h2) by the Poisson equation in exact Fractions; D = (pi2 da_star/drho,
p1 dc1/drho) with pi2 = P(n_t = 2), p1 = P(n_{t-1} = 2, K_{t-1} = 0); c = SD(rho_hat)*sqrt(M),
smaller is better; c_A = sqrt(Omega_11)/|D_1| reproduces T47 c_cond in all 15 cells.

| d | rho | c_A (= T47 c_cond) | lag-only c_C | joint c_J | c_J/c_A | corr(h1,h2) |
|---|---:|---:|---:|---:|---:|---:|
| 1/4 | 0 | 40.63 | 41.12 | 39.08 | 0.962 | +0.830 |
| 1/4 | 1/4 | 30.44 | 29.16 | 28.43 | 0.934 | +0.832 |
| 1/4 | 1/2 | 21.76 | 19.98 | 19.75 | 0.908 | +0.835 |
| 1/4 | 3/4 | 14.64 | 13.00 | 12.95 | 0.884 | +0.840 |
| 1/4 | 9/10 | 11.34 | 9.76 | 9.76 | 0.861 | +0.846 |
| 1/2 | 0 | 13.16 | 13.72 | 12.62 | 0.959 | +0.770 |
| 1/2 | 1/4 | 11.13 | 10.92 | 10.39 | 0.933 | +0.777 |
| 1/2 | 1/2 | 9.33 | 8.63 | 8.41 | 0.902 | +0.783 |
| 1/2 | 3/4 | 7.79 | 6.73 | 6.68 | 0.857 | +0.786 |
| 1/2 | 9/10 | 7.24 | 5.76 | 5.76 | 0.795 | +0.777 |
| 1 | 0 | 5.15 | 6.29 | 5.07 | 0.985 | +0.693 |
| 1 | 1/4 | 5.09 | 5.58 | 4.89 | 0.961 | +0.709 |
| 1 | 1/2 | 4.98 | 4.86 | 4.55 | 0.914 | +0.716 |
| 1 | 3/4 | 4.90 | 4.10 | 4.03 | 0.823 | +0.703 |
| 1 | 9/10 | 5.14 | 3.61 | 3.60 | 0.701 | +0.649 |

The lag moment sharpens the estimator in every cell (c_J < c_A always) and the gain grows with
persistence: 4-14% at d = 1/4, 4-20% at d = 1/2, 1.5-30% at d = 1 (ratio strictly decreasing in
rho on the 200-step grid at every dose). The lag-only sensor c_C is slightly worse than the level
sensor at rho = 0 for every dose and at (d = 1, rho = 1/4) (5.58 vs 5.09), and clearly better at
d = 1, rho >= 1/2 (4.86 / 4.10 / 3.61). The ordering c_J(1) < c_J(1/2) < c_J(1/4) holds at every
rho. The T47 unconditional switch-count sensor c_k(1) still beats the lag-augmented d = 1/2 sensor
at rho in {0, 1/4, 1/2} (7.24 < 12.62, 7.35 < 10.39, 7.72 < 8.41) and is beaten at rho in
{3/4, 9/10} (8.80 > 6.68, 11.37 > 5.76). The prereg P3 sentence said this crossover "moves from
rho = 1/2 (T47) to rho = 3/4"; that phrasing mis-stated T47, whose own crossover was already at
rho = 3/4 (T47 c_cond(1/2) = 9.33 at rho = 1/2 beats c_k = 7.72, and 7.79 at rho = 3/4 loses to
8.80). The numeric clauses of P3 hold; the crossover position is unchanged at rho = 3/4 and the lag
moment only widens the lag sensor's edge at high rho (7.79 -> 6.68 at rho = 3/4; 7.24 -> 5.76 at
rho = 9/10).

## C. Cost verdict is unchanged (FACT + COMPUTATIONAL)

Matched T46 baseline precision at rho = 1/4 (c_A = 7.18) with the lag-augmented d = 1 sensor needs
M = (4.889/7.18)^2 * 10000 = 4636 group-periods instead of T47's 5020 (7.6% fewer), costing
-128.1 / +174.9 / +673.2 at rho = 1/4, 1/2, 9/10. The sign pattern of w_d(rho) = C_d(rho) - 33/20
is identical to T47 (negative only where T47's table is negative, including the three rho = 0
cells), so a dose-1 probe is still a blind release and the free baseline time-link sensor still
dominates positive-dose measurement. At M = 10000 every w > 0 cell has measurement loss at least
100x the expected decision regret (29.4 vs 0.00000 at (1/4, 9/10); 590.2 / 377.2 / 1451.9 vs
0.00000 / 0.00005 / 0.00000).

## D. Confirmatory simulation and pre-registered predictions (COMPUTATIONAL)

Design (preregistered): T = 40 periods, M in {2000, 10000} group-periods, d in {1/4, 1/2, 1}, rho in
{0, 1/4, 1/2, 9/10}, replicates 1500 / 800, seed 20261229, numpy PCG64, one stream. Estimator:
grid GMM minimiser of g(theta)^T W g(theta) over 401 exact theta points (0 .. 0.9995), g(theta) =
(A_hat - a_star(theta) p2_hat, C_hat - c1(theta) p1_hat), oracle weight W = Omega(rho)^{-1}; one
parabolic refinement step using the minimiser and its two neighbours, so the estimate extrapolates
past the grid boundary (not clamped).

| M | d | rho | SD*sqrt(M) | c_J exact | SD/c_J | bias | P(release) | regret | measurement loss |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2000 | 1/4 | 1/4 | 20.71 | 28.43 | 0.728 | -0.0939 | .603 | .01098 | -137.6 |
| 2000 | 1/4 | 1/2 | 19.76 | 19.75 | 1.000 | -0.1233 | .413 | .01556 | -100.7 |
| 2000 | 1/4 | 9/10 | 15.25 | 9.76 | 1.563 | -0.0727 | .073 | .01065 | +5.9 |
| 2000 | 1/2 | 1/4 | 10.50 | 10.39 | 1.011 | -0.0312 | .695 | .00842 | -145.3 |
| 2000 | 1/2 | 1/2 | 9.01 | 8.41 | 1.071 | -0.0283 | .256 | .00966 | -64.4 |
| 2000 | 1/2 | 9/10 | 6.41 | 5.76 | 1.113 | -0.0259 | .003 | .00048 | +118.0 |
| 2000 | 1 | 1/4 | 5.13 | 4.89 | 1.050 | -0.0085 | .843 | .00433 | -55.3 |
| 2000 | 1 | 1/2 | 4.61 | 4.55 | 1.013 | -0.0094 | .093 | .00350 | +75.4 |
| 2000 | 1 | 9/10 | 3.60 | 3.60 | 0.999 | -0.0071 | .000 | .00000 | +290.4 |
| 10000 | 1/4 | 0 | 25.94 | 39.08 | 0.664 | +0.0108 | .901 | .00905 | -818.3 |
| 10000 | 1/4 | 1/4 | 26.56 | 28.43 | 0.934 | -0.0400 | .667 | .00919 | -687.8 |
| 10000 | 1/4 | 1/2 | 21.11 | 19.75 | 1.069 | -0.0431 | .281 | .01061 | -503.3 |
| 10000 | 1/4 | 9/10 | 11.29 | 9.76 | 1.157 | -0.0225 | .000 | .00000 | +29.4 |
| 10000 | 1/2 | 0 | 11.45 | 12.62 | 0.908 | +0.0023 | 1.000 | .00000 | -1050.1 |
| 10000 | 1/2 | 1/4 | 10.62 | 10.39 | 1.023 | -0.0076 | .869 | .00363 | -726.7 |
| 10000 | 1/2 | 1/2 | 8.67 | 8.41 | 1.031 | -0.0112 | .068 | .00255 | -321.8 |
| 10000 | 1/2 | 9/10 | 5.69 | 5.76 | 0.988 | -0.0072 | .000 | .00000 | +590.2 |
| 10000 | 1 | 0 | 5.30 | 5.07 | 1.045 | -0.0026 | 1.000 | .00000 | -916.6 |
| 10000 | 1 | 1/4 | 4.90 | 4.89 | 1.002 | -0.0046 | .990 | .00028 | -276.3 |
| 10000 | 1 | 1/2 | 4.49 | 4.55 | 0.987 | -0.0046 | .001 | .00005 | +377.2 |
| 10000 | 1 | 9/10 | 3.59 | 3.60 | 0.995 | -0.0029 | .000 | .00000 | +1451.9 |

(Reference rows at rho = 0: M = 2000 d = 1/4/1/2/1 -> 20.14 / 10.60 / 5.31; M = 10000 ->
25.94 / 11.45 / 5.30.)

Pre-registered predictions checked:

- P1 (lag boundary law) PASS. c1(d, 0) = a_star(d, 0) = 0.175 / 0.250 / 0.400; c1 < a_star and
  dc1 < 0 at all 200 grid points above zero; c1(1, rho) = (2 - rho)/5 exact on the grid.
- P2 (exact gain) PARTIALLY REFUTED. c_J < c_A in all 15 cells, ratio strictly decreasing in rho at
  every dose, ratio 0.701 at (1, 9/10) and 0.962 at (1/4, 0), c_C > c_A at rho = 0 for every dose;
  but c_C < c_A at every rho > 0 fails at one cell: (d = 1, rho = 1/4), c_C = 5.58 > c_A = 5.09.
- P3 (ranking and crossover) PASS on its numeric clauses. c_J(1) < c_J(1/2) < c_J(1/4) at every
  rho; c_k(1) 7.24 / 7.35 / 7.72 < c_J(1/2) 12.62 / 10.39 / 8.41 at rho = 0, 1/4, 1/2 and 8.80 /
  11.37 > 6.68 / 5.76 at rho = 3/4, 9/10. The prereg's "crossover moves from rho = 1/2 to rho =
  3/4" is a mis-statement of T47 (its crossover was already at rho = 3/4); corrected in Section B.
- P4 (simulation precision) PARTIALLY REFUTED. M = 10000: 11 of 12 cells within -9.2% .. +15.7% of
  c_J, but (d = 1/4, rho = 0) is 0.664x c_J (25.94 vs 39.08) - below the band, not above it; M =
  2000 d in {1/2, 1}: within -16% .. +11% of c_J; at d = 1/4, M = 2000, rho = 9/10 is inflated
  1.563x but rho = 1/2 is not (1.000x).
- P5 (bias) PASS. M = 10000 |bias| < 0.03 in every d in {1/2, 1} cell (max 0.0112 at (1/2, 1/2));
  d = 1/4 bias -0.0400 / -0.0431 / -0.0225 at rho = 1/4, 1/2, 9/10.
- P6 (cost verdict unchanged) PASS. Matched M = 4636 (7.6% below 5020), cost -128.1 / +174.9 /
  +673.2; w sign pattern identical to T47; every w > 0 cell at M = 10000 has loss >= 100x regret.
- P7 (decision) PASS. M = 10000 wrong decision 1.0% (d = 1, rho = 1/4) and 0.1% (d = 1, rho = 1/2);
  33.3% and 71.9% at d = 1/4; P(release) nonincreasing in rho in every (d, M) block.

## E. Scope and non-claims

Synthetic only; world H only; binary release decision {0, 1}; T = 40 periods; the oracle weight
Omega(rho)^{-1} is the exact long-run covariance at the true cell rho (the simulation tests the
delta-method variance, not a feasible two-step GMM); the theta grid is 401 exact points with one
parabolic step, extrapolated past the boundary; the local delta method over-predicts finite-sample
SD where the model slope steepens with rho (d = 1/4, rho = 0: 39.08 vs 25.94) and under-predicts at
M = 2000, d = 1/4, rho = 9/10 (9.76 vs 15.25); finite-T long-run variance is the T47 chain limit;
rho = 1 excluded; response drift, learning, adaptive dosing and the combined unknown-(u, v)
estimator are not modeled; no Ruby mirror; no empirical data; not a theorem-level result. 2.11
remains OPEN and all scientific HOLDs remain. Inbox unchecked in this round (no Notion access).

## F. Paper angles

1. A lag-1 stay-then-switch rate is a second, separate positive-dose signal about persistence: it
   equals the level moment under fresh shocks and falls strictly below it under persistence (exact
   linear law (2 - rho)/5 at full dose), lifting the T47 sensor's precision by up to 30% without
   any extra dose.
2. The T47 cost verdict is robust to the extra moment: matching the free baseline precision still
   requires ~4600-5000 dose-1 group-periods whose welfare cost is positive whenever release is the
   wrong decision, so better timing information inside the same probe does not turn a blinded
   release into a cheap measurement.
3. Exact Markov-additive covariance of a two-moment (level + lag) trajectory estimator on a 12-state
   augmented chain as a reusable precision certificate for this family.

## G. Reproduction

```
python ruby/rithm211/r66_t48_time_link_sensor.py
python -m unittest discover -s ruby/rithm211 -p 'test_r66_t48_time_link_sensor.py' -v
```
Outputs: `R66_T48_RESULTS.json` (sha256 584d6353402941611812fe921b8a32dc10833be03d4d317854371bd771f756ab,
byte-identical across two runs), 9 tests pass, `TEST_RECEIPT_T48.txt`. Existing T45 (3), T46 (4) and
T47 (7) python suites also pass from `ruby/rithm211` (23 tests in total).

## H. Next T48 steps

1. Feasible two-step GMM (estimated weight) and an adaptive dose rule that trades the known welfare
   cost w_d(rho) against the lag-moment gain.
2. Combined estimator when the fiber point (u, v) is unknown: baseline time-links for rho plus
   reset snapshots for (u, v), priced together (T47 next step 4, untouched).
3. Response drift / learning after release (T46 next step 2) and the T45 finite-action continuum
   certificate.
4. Independent empirical data remains the binding gate.

# RITHM-2.11 R66-T48 — Lag-1 Stay-Then-Switch Time-Link Sensor at a Positive Dose: preregistration (2026-12-29)

Base `WhoSia/RITHM` `main` `e995288b` (T47 handoff). Parent T47
`RITHM_R66_T47_POSITIVE_DOSE_SENSOR_20261226.md`; T46 `RITHM_R66_T46_FINITE_PERSISTENCE_20261225.md`;
T45/T43 fiber. OPEN, synthetic theory, no participant data. T47 next step 1 asked for time-link (lag)
information at a positive dose, combined with the level moment, for a single trajectory estimator.
This is the question, method and refutation rule committed BEFORE the confirmatory simulation; the
result is written in `RITHM_R66_T48_TIME_LINK_SENSOR_20261229.md`.

## Question

World H (T45/T46/T47): two actors, route-A gate Q in {1/10, 1/2} with weights {1/4, 3/4}, route-B
gate 3/10, baseline switch s=1/10, baseline stationary cost 33/20 for every rho. A common shock z
persists with probability rho and is redrawn from the world weights otherwise. At a positive dose d
the natural trajectory of T47 observes the switch count K_t in {0, 1, 2} of group-period t. Write
u_t = K_t/2, n_t = the number of actors on route A at period t; the T47 level sensor is defined on
both-on-A periods (n_t = 2) and gives a_star(d, rho) = E[u_t | n_t = 2], the T43 conditional moment
whose exact per-group-period precision is c_A = c_cond of T47 (5.15 / 5.09 / 4.98 / 4.90 / 5.14 at
d = 1; 13.16 ... 7.24 at d = 1/2; 40.63 ... 11.34 at d = 1/4; rho = 0 ... 9/10).

The lag-1 time-link uses the previous period: on the sub-event n_{t-1} = 2 and K_{t-1} = 0 (both
actors were on route A at t-1 and neither switched, so n_t = 2 again), define

  c1(d, rho) = E[u_t | n_{t-1} = 2, K_{t-1} = 0].

Ask:

1. What is the exact lag moment c1(d, rho), its derivative dc1/drho, and its exact relation to the
   level moment a_star(d, rho) at rho = 0 and at rho > 0?
2. What is the exact per-group-period precision SD(rho_hat)*sqrt(M) of the single trajectory
   two-moment estimator built from the centered level h1_t = 1{n_t=2}(u_t - a_star(d,rho)) and the
   centered lag h2_t = 1{n_{t-1}=2,K_{t-1}=0}(u_t - c1(d,rho)), with optimal (inverse long-run
   covariance) weighting, and how much does the lag moment sharpen the T47 level sensor c_A?
3. Priced in the same welfare units as T47 (per-group-period stationary cost C_d(rho) - 33/20), does
   the lag-augmented sensor change the T47 verdict that the free baseline time-link sensor dominates
   positive-dose measurement?

No empirical data, no participant data, no causal claim. Synthetic exact arithmetic and fixed-seed
simulation only.

## Frozen exact objects (deterministic, Fraction, computed from the world-H model)

Exact augmented chain: state (n_t, z_t, kprev) where kprev in {none, K=0, K=1, K=2} records whether
n_{t-1} = 2 and which switch count K_{t-1} produced n_t = 2 - K_{t-1}; 24 states, 12 reachable for
every (d, rho) with d > 0, rho < 1. Emissions on the transition (s_t -> s_{t+1}):
h1_t = (K_t/2 - a_star) 1{n_t=2}, h2_t = (K_t/2 - c1) 1{kprev = 1}. Long-run (Markov additive)
covariance Omega of (h1, h2) by the Poisson equation on the 12-state restricted chain (exact
Fractions); derivative D = (pi2 * da_star/drho, p1 * dc1/drho) with pi2 = P(n_t = 2) and
p1 = P(n_{t-1} = 2, K_{t-1} = 0). Delta-method per-group-period precision: c_A = sqrt(Omega_11)/|D_1|
(equal to T47 c_cond by construction), c_C = sqrt(Omega_22)/|D_2|, optimal-weight two-moment
c_J = sqrt( (D^T Omega^{-1} D)^{-1} ), smaller is better; correlation corr = Omega_12 / sqrt(Omega_11
Omega_22).

| d | rho | a_star | c1 | dc1/drho | c_A | c_C | c_J | c_J/c_A | corr |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1/4 | 0 | 0.175000 | 0.175000 | -0.016894 | 40.63 | 41.12 | 39.08 | 0.962 | +0.830 |
| 1/4 | 1/4 | 0.170932 | 0.170034 | -0.023241 | 30.44 | 29.16 | 28.43 | 0.934 | +0.832 |
| 1/4 | 1/2 | 0.165449 | 0.163109 | -0.032875 | 21.76 | 19.98 | 19.75 | 0.908 | +0.835 |
| 1/4 | 3/4 | 0.157637 | 0.153097 | -0.048611 | 14.64 | 13.00 | 12.95 | 0.884 | +0.840 |
| 1/4 | 9/10 | 0.151106 | 0.144762 | -0.063449 | 11.34 | 9.76 | 9.76 | 0.861 | +0.846 |
| 1/2 | 0 | 0.250000 | 0.250000 | -0.065823 | 13.16 | 13.72 | 12.62 | 0.959 | +0.770 |
| 1/2 | 1/4 | 0.235854 | 0.232115 | -0.077480 | 11.13 | 10.92 | 10.39 | 0.933 | +0.777 |
| 1/2 | 1/2 | 0.219555 | 0.211142 | -0.090555 | 9.33 | 8.63 | 8.41 | 0.902 | +0.783 |
| 1/2 | 3/4 | 0.200604 | 0.186703 | -0.105241 | 7.79 | 6.73 | 6.68 | 0.857 | +0.786 |
| 1/2 | 9/10 | 0.187693 | 0.170200 | -0.114915 | 7.24 | 5.76 | 5.76 | 0.795 | +0.777 |
| 1 | 0 | 0.400000 | 0.400000 | -0.200000 | 5.15 | 6.29 | 5.07 | 0.985 | +0.693 |
| 1 | 1/4 | 0.358572 | 0.350000 | -0.200000 | 5.09 | 5.58 | 4.89 | 0.961 | +0.709 |
| 1 | 1/2 | 0.318524 | 0.300000 | -0.200000 | 4.98 | 4.86 | 4.55 | 0.914 | +0.716 |
| 1 | 3/4 | 0.279325 | 0.250000 | -0.200000 | 4.90 | 4.10 | 4.03 | 0.823 | +0.703 |
| 1 | 9/10 | 0.256017 | 0.220000 | -0.200000 | 5.14 | 3.61 | 3.60 | 0.701 | +0.649 |

Exact 200-step grid (rho = i/200, i = 0..199): c1(d, 0) = a_star(d, 0) exactly for every dose;
c1(d, rho) < a_star(d, rho) at every rho > 0 (min gap 0.000014 / 0.000065 / 0.000154 at d = 1/4,
1/2, 1); dc1/drho < 0 at every grid rho > 0; at d = 1, c1(1, rho) = (2 - rho)/5 exactly on the grid
(dc1 = -1/5).

T47 reference values used below: rho* = 0.3563377855762418 (release iff rho < rho*), T46 baseline
precision c_A = 7.18 at rho = 1/4 (N = 10000), T47 level-only matched-precision M = 5020 dose-1
group-periods with welfare cost -139 / +189 / +729 at rho = 1/4, 1/2, 9/10; T47 unconditional
switch-count precision c_k(1) = 7.24 / 7.35 / 7.72 / 8.80 / 11.37 (rho = 0 ... 9/10).

## Estimators and design (fixed before the confirmatory run)

- Natural-trajectory simulator of T47 (T = 40 periods, uniform initial routes, world-weight z,
  route-A switch probability a_z and route-B switch probability b at dose d, z persists with
  probability rho; numpy PCG64, one stream, seed 20261229).
- Per replicate and group (pooled over G = M/40 groups and t = 1..T-1):
  p2_hat = mean 1{n_t=2}, A_hat = mean 1{n_t=2} u_t, p1_hat = mean 1{kprev=1},
  C_hat = mean 1{kprev=1} u_t; sample moments g(theta) = (A_hat - a_star(theta) p2_hat,
  C_hat - c1(theta) p1_hat). rho_hat = argmin over a 401-point exact theta grid (0 .. 0.9995,
  step 0.0025) of g(theta)^T W g(theta) with the oracle weight W = Omega(rho)^{-1} (exact long-run
  covariance at the true cell rho), refined by one parabolic step on the three grid points around
  the minimiser. No clamping; no re-seeding.
- M in {2000, 10000} (G = 50, 250), d in {1/4, 1/2, 1}, rho in {0, 1/4, 1/2, 9/10}; replicates 1500
  (M = 2000) and 800 (M = 10000), iterated (M, d, rho) as in T47.
- Per cell: bias, SD (ddof = 1), SD*sqrt(M), 5/50/95% quantiles, P(release), T46 decision regret,
  measurement loss M*(C_d(rho) - 33/20), total loss, and the sample checks c1_hat < a_hat for
  rho > 0 / c1_hat = a_hat at rho = 0 only in exact arithmetic.
- Exact checks: 200-step grid scan per dose for c1, dc1 and the T47 c_k(1) crossover; the 15 exact
  cells above; c_A reproduces the T47 c_cond values to the printed precision in all 15 cells.

## Predictions and refutation rule

- P1 (lag boundary law): exact c1(d, 0) = a_star(d, 0) = 0.175 / 0.250 / 0.400 at d = 1/4, 1/2, 1;
  c1(d, rho) < a_star(d, rho) and dc1/drho < 0 at every one of the 200 grid points with rho > 0 at
  every dose; at d = 1 c1(1, rho) = (2 - rho)/5 on the grid. Refuted otherwise.
- P2 (exact gain): c_J < c_A in all 15 cells; c_J/c_A strictly decreasing in rho on the grid for
  every dose (checked at 0.05 spacing); ratio 0.701 <= 0.75 at (d=1, rho=9/10) and ratio 0.962 >
  0.95 at (d=1/4, rho=0); c_C < c_A at every rho > 0 of every dose while c_C > c_A at rho = 0 for
  every dose. Refuted otherwise.
- P3 (ranking and crossover shift): c_J(d=1) < c_J(d=1/2) < c_J(d=1/4) at every rho in the table;
  the T47 unconditional switch-count sensor still beats the lag-augmented d=1/2 sensor only at
  rho in {3/4, 9/10} (c_k(1) 7.24 / 7.35 / 7.72 < c_J(1/2) 12.62 / 10.39 / 8.41 at rho = 0, 1/4, 1/2;
  reversed 8.80 > 6.68, 11.37 > 5.76 at rho = 3/4, 9/10), so the crossover moves from rho = 1/2
  (T47) to rho = 3/4. Refuted otherwise.
- P4 (simulation precision): at M = 10000 simulated SD*sqrt(M) is within +-20% of c_J in every
  cell; at M = 2000 every d in {1/2, 1} cell is within +-25% of c_J; at M = 2000 the d = 1/4,
  rho in {1/2, 9/10} cells exceed c_J by more than 15% (curvature inflation). Refuted otherwise.
- P5 (bias): at M = 10000 |mean(rho_hat) - rho| < 0.03 in every d in {1/2, 1} cell; at least one
  d = 1/4, rho > 0 cell has |bias| > 0.02. Refuted otherwise.
- P6 (cost verdict unchanged): matched T46 precision at rho = 1/4 (c_A = 7.18) with the
  lag-augmented d = 1 sensor needs M = (4.889/7.18)^2 * 10000 = 4638 group-periods (7.6% fewer than
  T47's 5020), costing -128 / +175 / +673 at rho = 1/4, 1/2, 9/10 (still positive at rho >= 1/2);
  the sign pattern of w_d(rho) is the T47 table's (negative only at (1,1/4), (1/2,1/4), (1/2,1/2),
  (1/4,1/4), (1/4,1/2), (1/4,3/4)); at M = 10000 every w > 0 cell has measurement loss >= 100x the
  expected decision regret. Refuted otherwise.
- P7 (decision): at M = 10000 wrong-decision probability is <= 10% for d = 1 at rho in {1/4, 1/2}
  and > 15% for d = 1/4 at rho in {1/4, 1/2}; P(release) is nonincreasing in rho in every (d, M)
  block. Refuted otherwise.

No re-seeding, no post-hoc change of estimator, thresholds or design. Every failed prediction is
reported in the result note. 2.11 stays OPEN; all scientific HOLDs remain.

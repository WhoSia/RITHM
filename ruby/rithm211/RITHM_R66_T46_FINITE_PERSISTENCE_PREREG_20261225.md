# RITHM-2.11 R66-T46 — Finite-Sample Persistence Identification: preregistration (2026-12-25)

Base `WhoSia/RITHM` `main` after `51532e3` (CI repair). Parent T45
`ruby/rithm211/RITHM_R66_T45_FULL_FIBER_DECISION_20261202.md`. OPEN, synthetic theory; 2.11
scientific HOLDs retained. This is the question, method and refutation rule committed BEFORE the
simulation output; the result is written in `RITHM_R66_T46_FINITE_PERSISTENCE_20261225.md`.

## Question

In the T45 persistent-common-shock family (two-actor group, baseline dose d=0, world H:
Q in {1/10, 1/2} with weights {1/4, 3/4}; B gate 3/10; baseline switch s=1/10), T45 showed that
reset snapshots cannot identify the shock persistence rho, while the conditional baseline gate
lag covariance equals rho Var(Q)/(1-s)^2 = rho/27 in this family.

1. With FINITE baseline labelled trajectories, how biased and how noisy is the persistence
   estimator, and how often does the estimate choose the wrong full-release decision?
2. If rho drifts inside the measurement window (piecewise constant), how far can the pooled
   estimate and the transported stationary cost be from the deployment regime?

No empirical data, no participant data, no causal claim. Only synthetic simulation and exact
rational stationary arithmetic.

## Frozen exact objects (deterministic, computed from the T45 model)

World H full-release stationary cost C_full(rho) (exact Fraction stationary distribution of the
6-state (n,z) chain; reproduces T45: C(0)=15599/10010, C(1/2)=334151/197990,
C(9/10)=509027/283550, C(99/100)=152142541/83599450, baseline 33/20=1.65):

- C_full is strictly increasing on [0,1). Threshold rho* is the unique root of
  C_full(rho)=33/20; exact rational bisection bracket recorded in the results JSON.
  Release is welfare-improving iff rho < rho*. Decision rule: release iff rho_hat < rho*.
- Grid secant bound M = max over rho_i=i/1000 (i=1..999) of (C(rho_i)-C(rho_{i-1}))*1000
  (computational Lipschitz proxy on the grid, not a symbolic derivative certificate).

## Observables and estimators (baseline d=0)

Per group, T observed periods, T+2 simulated to close two consecutive no-switch pairs. Actors
keep identities; each actor switches with probability s=1/10 independent of z and route. Route-A
actor categories: inactive 1-q_z, gate q_z-s, switch s; route-B actor: inactive 1-QB, gate
QB-s, switch s. Shocks: z' = z with probability rho, else redrawn from the world weights.

- V_hat: cross-actor sample covariance of gate indicators R_1, R_2 over periods where both actors
  are on route A (two-A-actor gate covariance; population value Var(Q)=3/100 in both T45 worlds).
- L_hat: sample covariance of consecutive gate indicators (R_t, R_{t+1}) over actor-period pairs
  with the actor on route A at t, t+1 and t+2 (i.e. two consecutive no-switch decisions on A).
  Population value rho/27.
- rho_hat_known = (1-s)^2 * L_hat / (3/100) = 27 * L_hat (uses the T45 family constant
  Var(Q)=3/100, same in both worlds).
- rho_hat_plug = (1-s)^2 * L_hat / V_hat (estimates Var(Q) from the same data; undefined when
  V_hat <= 0 and reported as NaN fraction).

## Design (fixed before the confirmatory run)

- T = 40 periods; N group-periods in {2000, 10000, 50000} (G = N/T in {50, 250, 1250});
  replicates 1500 / 800 / 300 respectively.
- True rho in {0, 1/4, rho*_float, 1/2, 9/10}. numpy PCG64, seed 20261225, one stream.
- Reported per cell: bias, SD (ddof=1), RMSE for both estimators; NaN fraction of plug-in;
  P(release) under the decision rule; expected decision regret
  E[max(0, C(rho)-33/20) 1{release} + max(0, 33/20-C(rho)) 1{stay}].
- Drift scenario: rho_t = 0 for t < T(1-lambda), rho_t = 9/10 afterwards; lambda in {0.2, 0.5};
  G=4000, T=40, 300 replicates, PCG64 seed 20261226. Report pooled rho_hat_known mean, SD,
  P(release), and the exact transport error bound M*|rho_current - rho_pooled|.

## Predictions and refutation rule

- P1 (unbiasedness): for N >= 10000, |mean(rho_hat_known) - rho| < 3 Monte Carlo SE and < 0.02.
  Refuted by a larger systematic deviation.
- P2 (finite-sample scaling): SD(rho_hat_known)*sqrt(N) stays within [5.5, 8.5] across N and
  rho (expected exponent -1/2); plug-in SD is not smaller than known-Var SD at N >= 10000.
  Refuted otherwise.
- P3 (decision): at N=10000, wrong-decision probability <= 10% for rho in {1/4, 1/2}
  (|rho-rho*| >= 0.1); at N=2000 it exceeds 15% for at least one of those. Refuted otherwise.
- P4 (drift): pooled mean is within 0.02 of lambda*9/10; at lambda=0.2 pooled mean < rho* in
  >90% of replicates while current-regime C_full(9/10)=1.795193 > 1.65 (decision reversal,
  loss 0.145193); at lambda=0.5 pooled mean > rho*. Refuted otherwise.

Every failed prediction and every negative result is reported in the result note; no re-seeding,
no post-hoc change of the decision rule, hyperparameters or thresholds. Evidence labels:
FACT (exact rational value), COMPUTATIONAL (simulation), INFERENCE. Promotion/HOLD status
unchanged.

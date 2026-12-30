# RITHM-2.11 R66-T49 — Combined Estimator When the Fiber Point (u, v) Is Unknown

2026-12-31 KST. OPEN; synthetic theory, no participant data. Base `main` `8e8d102`; prereg
`RITHM_R66_T49_COMBINED_FIBER_PREREG_20261231.md` committed as `61a12b3` before the confirmatory
run. Parents T48 §H step 2, T47 §H step 4, T46 plug-in, T45/T43 fiber. Labels: FACT (exact
rational), COMPUTATIONAL (fixed-seed simulation), INFERENCE.

## A. The baseline cannot tell H from K at rho = 0 (FACT)

Two-point gate law on route A, s <= q1 < q2 <= 1. With m1 = E[Q], m2 = E[Q^2], u = E[1/Q]:
S = q1 + q2 = (u m2 - m1)/(u m1 - 1), P = q1 q2 = m1 S - m2, w = (q2 - m1)/(q2 - q1). The closed
form returns H and K exactly (tested).

| world | law | m1 | m2 | u | v | C_full(0) | right decision on rho = i/20 |
|---|---|---:|---:|---:|---:|---:|---|
| H | {1/10: 1/4, 1/2: 3/4} | 2/5 | 19/100 | 4 | 28 (fiber corner) | 15599/10010 = 1.558342 | release for i <= 7 |
| K | {1/5: 3/7, 11/20: 4/7} | 2/5 | 19/100 | 35/11 | 1525/121 = l(u) | 1366396/799585 = 1.708881 | never release |

Baseline cost is 33/20 for every law. At rho = 0 the whole baseline law depends on mu only through
(m1, m2), so H and K produce the same baseline data and opposite correct decisions. The T46/T48
time-link sensors therefore price rho only after mu is fixed; with mu unknown, a dose-1 reset
measurement of u (or another third-order moment) is needed for the decision itself.

## B. Confirmatory simulation (COMPUTATIONAL)

Seed 20261231, PCG64, T = 40, M in {2000, 10000} (600 / 300 replicates), n reset snapshots at
dose 1 in {200, 2000, 20000}. E0 = T46 plug-in rho_hat vs rho*_H = 0.356338 (assumes mu = H).
E1 = same rho_hat plus mu_hat from (m1_hat, m2_hat, u_hat), release iff C_full(rho_hat; mu_hat) <
33/20. Results JSON byte-identical across two runs.

| world | M | rho | SD(rho_hat)*sqrt(M) | E0 P(wrong) / regret | E1 n=200 | E1 n=2000 | E1 n=20000 | E1 projected (n=20000) |
|---|---:|---:|---:|---|---|---|---|---:|
| H | 2000 | 0 | 7.91 | .017 / .00153 | .328 / .03009 | .307 / .02811 | .303 / .02780 | .53 |
| H | 2000 | 1/4 | 16.58 | .285 / .00787 | .528 / .01460 | .482 / .01331 | .477 / .01317 | .54 |
| H | 2000 | 1/2 | 16.56 | .240 / .00905 | .278 / .01050 | .327 / .01232 | .322 / .01213 | .53 |
| H | 2000 | 9/10 | 156.49 | .002 / .00024 | .068 / .00992 | .080 / .01162 | .078 / .01137 | .51 |
| H | 10000 | 0 | 6.55 | .000 / .00000 | .123 / .01130 | .090 / .00825 | .090 / .00825 | .51 |
| H | 10000 | 1/4 | 8.37 | .120 / .00332 | .467 / .01289 | .370 / .01022 | .357 / .00985 | .55 |
| H | 10000 | 1/2 | 9.95 | .043 / .00163 | .143 / .00541 | .183 / .00691 | .183 / .00691 | .47 |
| H | 10000 | 9/10 | 15.97 | .000 / .00000 | .007 / .00097 | .000 / .00000 | .000 / .00000 | .50 |
| K | 2000 | 0 | 8.87 | .972 / .05721 | .113 / .00667 | .000 / 0 | .000 / 0 | .07 |
| K | 2000 | 1/2 | 20.04 | .252 / .02735 | .008 / .00091 | .000 / 0 | .000 / 0 | .08 |
| K | 10000 | 0 | 6.73 | 1.000 / .05888 | .107 / .00628 | .000 / 0 | .000 / 0 | .00 |
| K | 10000 | 1/2 | 9.71 | .027 / .00290 | .000 / 0 | .000 / 0 | .000 / 0 | .00 |

Predictions:

- P1 PASS. Exact inversion of H and K; costs as preregistered; C_full(rho; K) > 33/20 at all 20 grid points.
- P2 PASS. M = 10000, H: 6.55 / 8.37 / 9.95 / 15.97 vs T46 plug-in 6.75 / 8.37 / 10.75 / 15.45 (-7.4% .. +3.4%).
- P3 PASS. K, M = 10000: E0 releases with probability 1.000 at rho = 0 (regret 0.05888); E1 releases
  with probability 0.000 at rho in {0, 1/2} for n in {2000, 20000}.
- P4 PARTIALLY REFUTED. At n = 20000 the E1-E0 release gap at H, M = 10000 is 0.090 / 0.237 / 0.140 /
  0.000 (rho = 0 / 1/4 / 1/2 / 9/10), above 0.05 at three rho; the n = 200 clause holds (0.123 at rho = 0).
- P5 REFUTED. H, M = 10000, n = 2000: E1 regret 0.00825 / 0.01022 / 0.00691 / 0 vs bound 0.002 /
  0.00864 / 0.00526 / 0.002; fails at rho = 0, 1/4, 1/2.
- P6 PASS. Projection fraction 0.47-0.55 in H (q1 = s on the boundary), 0.00 in K at M = 10000, n = 20000.

## C. Reading (INFERENCE)

- Resets do their job where mu is wrong: in K they remove the E0 regret 0.0589 per deployment
  group-period with n = 2000. Priced per snapshot, n = 2000 snapshots pay off when each costs less
  than 0.0589 / 2000 = 2.9e-5 times the deployment length in group-periods (K, rho = 0).
- At H the combined decision is worse than the H-assuming one by 0.003-0.008 regret at M = 10000,
  and n = 2000 and n = 20000 give nearly the same numbers, so the extra error comes from the baseline
  m1_hat, m2_hat feeding the inversion (and the q1 = s boundary projection), not from u_hat. This
  attribution is an inference; no oracle-(m1, m2) run was made.
- The free baseline plug-in sensor (c = 6.55-15.97) stays noisier than the T48 dose-1 c_J (5.07-3.60),
  and T48 still needs mu known; T49 shows that "mu known" is the costly assumption, not rho precision.

## D. Scope and non-claims

Synthetic; two-point gate laws only; worlds H and K only; dose-1 resets only (d = 1/4, 1/2 not
run); reset snapshot welfare cost not modeled (only the break-even price above); E[1/Q^2] (v) is
not used, so the over-identification check and third-order baseline lag moments are untested; the
float projection rule is crude at the H boundary. No empirical data; 2.11 OPEN; all HOLDs remain.
Inbox unchecked in this round (scheduled run read only the Agent Directive hub and the dispatch queue).

## E. Next steps

1. Use v (both-switch rate in resets) as a second reset moment and test the over-identified fit.
2. Baseline-only third-order lag route (E[Q_t^2 Q_{t+1}]) for rho > 0, compared against resets.
3. Oracle-(m1, m2) control to confirm the Section C attribution; smoother boundary projection.

## F. Reproduction

```
python ruby/rithm211/r66_t49_combined_fiber.py
python -m unittest discover -s ruby/rithm211 -p 'test_r66_t49_combined_fiber.py' -v
```
`R66_T49_RESULTS.json` sha256 6b9e6eb4657e4a2c51140bec06b197cdf195fdd6ceac13b315124728bde5d0c9
(two runs), 6 tests, `TEST_RECEIPT_T49.txt`; T45-T48 python suites (23 tests) still pass (scipy
installed in the run environment for T45).

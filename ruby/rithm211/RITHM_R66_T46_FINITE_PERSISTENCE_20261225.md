# RITHM-2.11 R66-T46 — Finite-Sample Persistence Identification & Transport under Drift

2026-12-25 KST. OPEN; synthetic theory, no participant data. Base `main` `2e40e79` (prereg), parent
T45 `ruby/rithm211/RITHM_R66_T45_FULL_FIBER_DECISION_20261202.md`. Pre-registered question,
method and refutation rule: `RITHM_R66_T46_FINITE_PERSISTENCE_PREREG_20261225.md` (committed
before the confirmatory run). Evidence labels: FACT (exact rational), COMPUTATIONAL
(fixed-seed simulation), INFERENCE.

## A. Exact transport threshold (FACT)

World H of T45: two actors, route-A gate Q in {1/10, 1/2} with weights {1/4, 3/4}, route-B gate
3/10, baseline switch s=1/10, baseline dose 0. Persistent common shock z stays with probability
rho and is redrawn from the world weights otherwise (0 <= rho < 1). Exact Fraction stationary
distribution of the 6-state (n, z) chain reproduces T45:

| rho | full-release cost C_full(rho) exact | decimal |
|---|---:|---:|
| 0 | 15599/10010 | 1.558341658 |
| 1/4 | 6718087/4140910 | 1.622369721 |
| rho* | 33/20 | 1.65 |
| 1/2 | 334151/197990 | 1.687716551 |
| 9/10 | 509027/283550 | 1.795193088 |
| 99/100 | 152142541/83599450 | 1.819898827 |

C_full is strictly increasing on the 0.05 grid (tested), baseline = 33/20 = 1.65. The unique
threshold rho* with C_full(rho*) = 33/20 lies in the exact rational bisection bracket
[205414747947416345/576460752303423488, 821658991789665381/2305843009213693952] =
0.3563377855762418 (60 steps). Full release improves welfare iff rho < rho*.

Grid secant bound (0.001 grid over [0, 0.999]): M = 51877078023132000/188076712463532227 =
0.2758293536 per unit rho. This is a computational Lipschitz proxy, not a symbolic derivative
certificate.

## B. Estimators at baseline (FACT + COMPUTATIONAL)

Baseline labelled categories: route-A actor inactive 1-q_z, gate q_z-s, switch s; route-B actor
inactive 7/10, gate 1/5, switch 1/10. Exactly E[gate | no switch, route A] = 1/3 and
Var((q-s)/(1-s)) = 1/27; cross-actor gate covariance at two route-A actors = Var(Q) = 3/100.

- V_hat: cross-actor sample covariance of gate indicators over periods with both actors on A.
- L_hat: sample covariance of consecutive gate indicators for actor-period pairs on A at t, t+1,
  t+2 (two consecutive no-switch decisions on A).
- rho_hat_known = 27 L_hat; rho_hat_plug = (1-s)^2 L_hat / V_hat (NaN if V_hat <= 0).
- Decision rule (preregistered): release iff rho_hat < rho*.

Design: T = 40 periods, N = G*T group-periods, true rho in {0, 1/4, rho*, 1/2, 9/10}, seeds
20261225 (finite sample) and 20261226 (drift), numpy PCG64.

| N | rho | bias (known) | SD (known) | SD*sqrt(N) | SD (plug-in) | P(release) | expected regret | always-stay | always-release |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2000 | 0 | -.0128 | .1547 | 6.92 | .2585 | .993 | .00061 | .09166 | 0 |
| 2000 | .25 | +.0006 | .1574 | 7.04 | .2840 | .754 | .00680 | .02763 | 0 |
| 2000 | rho* | -.0100 | .1589 | 7.11 | .3559 | .532 | .00000 | 0 | 0 |
| 2000 | .5 | -.0020 | .1550 | 6.93 | .4078 | .181 | .00684 | 0 | .03772 |
| 2000 | .9 | -.0128 | .1888 | 8.44 | 1.7997 | .001 | .00019 | 0 | .14519 |
| 10000 | 0 | +.0021 | .0658 | 6.58 | .0675 | 1.000 | .00000 | .09166 | 0 |
| 10000 | .25 | -.0017 | .0718 | 7.18 | .0837 | .921 | .00218 | .02763 | 0 |
| 10000 | rho* | -.0008 | .0673 | 6.73 | .0929 | .494 | .00000 | 0 | 0 |
| 10000 | .5 | -.0035 | .0697 | 6.97 | .1075 | .016 | .00061 | 0 | .03772 |
| 10000 | .9 | -.0035 | .0868 | 8.68 | .1545 | .000 | .00000 | 0 | .14519 |
| 50000 | 0 | +.0008 | .0301 | 6.74 | .0303 | 1.000 | .00000 | .09166 | 0 |
| 50000 | .25 | -.0010 | .0318 | 7.10 | .0348 | 1.000 | .00000 | .02763 | 0 |
| 50000 | rho* | -.0023 | .0301 | 6.72 | .0377 | .553 | .00000 | 0 | 0 |
| 50000 | .5 | -.0007 | .0310 | 6.93 | .0431 | .000 | .00000 | 0 | .03772 |
| 50000 | .9 | +.0047 | .0356 | 7.97 | .0676 | .000 | .00000 | 0 | .14519 |

Plug-in NaN fraction was 0.003 or less in every cell; at N=2000 the plug-in heavy right tail
(sd 1.80 at rho=.9) is the denominator noise of V_hat. Expected regret is E[max(0, C-1.65) on
release + max(0, 1.65-C) on stay]; always-stay and always-release columns give the no-data
benchmarks at that rho.

Read-out: the known-Var estimator is essentially unbiased at N >= 10000 (|bias| <= .0047,
within Monte Carlo error); its SD scales as c/sqrt(N) with c about 6.6-7.2 for rho <= .5 and
7.97-8.68 at rho = .9. At N = 10000 the 90% interval of rho_hat at rho=.25 is [.130, .368],
which crosses rho* = .356: wrong decisions are 7.9% at rho=.25 and 1.6% at rho=.5. At N = 2000
errors are 24.6% and 18.1% and expected regret reaches 0.0068; both are many times smaller
than the no-data benchmarks (0.0917 at rho=0, 0.1452 at rho=.9). The plug-in estimator is
never more accurate; at N=2000 it is much noisier.

## C. Pre-registered predictions (checked, incl. partial failure)

- P1 (unbiasedness, N >= 10000): PASS. |bias| < .005 and at most ~2.3 Monte Carlo SE.
- P2 (SD*sqrt(N) in [5.5, 8.5] and plug-in not smaller): PARTIALLY REFUTED. Constant holds for
  rho <= .5 (6.58-7.18) and for most rho=.9 cells (8.44, 7.97), but the rho=.9, N=10000 cell is
  8.68, outside the pre-registered band. Plug-in SD is not smaller than known-Var SD at
  N >= 10000 in every cell.
- P3 (decision error): PASS. At N=10000 errors are 7.9% (rho=.25) and 1.6% (rho=.5), both
  <= 10%; at N=2000 they are 24.6% and 18.1%, above 15%.
- P4 (drift): PASS, see below.

## D. Persistence drift inside the window (COMPUTATIONAL + exact bound)

rho_t = 0 before period cut, 9/10 afterwards (T=40, G=4000, 300 replicates). The pooled
estimator averages the regimes: observed mean pooled rho_hat = .18094 for final fraction
lambda = .2 (cut 32) and .44886 for lambda = .5 (cut 20), matching lambda*0.9 to within .001.

- lambda = .2: pooled estimate .181 < rho* so the pooled rule releases in 100% of replicates,
  but the final (deployment) regime has rho=.9, C_full = 1.795193 > 1.65. Decision reversal:
  realized loss 0.145193 per group-period. Exact pooled-target cost C(.18) = 1.604312; actual
  transport error 0.190881 <= M*|0.9 - 0.18| = 0.198597.
- lambda = .5: pooled .449 > rho* so the rule stays (correct for the final regime); transport
  error 0.120655 <= M*|0.9 - 0.45| = 0.124123.

So even a linear-in-rho pooled statistic can be transported with error bounded by
M*|rho_deploy - rho_pooled| (M from Section A), but the binary release decision is not
drift-robust: the same pooled number selects release when the current regime needs stay.

## E. Scope and non-claims

Synthetic only; no participant or observational data; not a theorem-level result (exact
rational stationary arithmetic + fixed-seed simulation). World L (T45 endpoint) has
C_full 1.844-1.862 > 1.65 for every rho, so release never helps there and no threshold exists;
the decision analysis uses world H only. Identification requires the labelled "gate"
(category between inactive and switch); switch/no-switch alone is independent of z at baseline
(T42/T45), and treating an unlabelled binary as a gate would break the estimator. rho = 1 is
excluded (singular transition). The slope bound is a 0.001-grid secant maximum, not a proof.
Simulation study fixes T=40 and the preregistered seeds; P2's rho=.9 deviation is reported, not
re-tuned. No Ruby mirror of this script was authored for the absent-Ruby environment; the
2.11 Ruby mainline is unchanged. 2.11 remains OPEN and all scientific HOLDs remain.

## F. Reproduction

```
python ruby/rithm211/r66_t46_finite_persistence.py
python -m unittest discover -s ruby/rithm211 -p 'test_r66_t46_finite_persistence.py' -v
```
Outputs: `R66_T46_RESULTS.json` (sha256 ea9cdc8f63e9724babcf4520e92190961ba8796d43daeceaf2812048de924b02,
byte-identical across two runs), 4 tests pass, `TEST_RECEIPT_T46.txt`.

## G. Next T46 steps

1. Combined reset/time-link sensor with measurement cost: baseline gate links identify rho but
   need N ~ 10^4-10^5 group-periods; compare against a positive-dose joint measurement of (u, v)
   per group-period and price the acquisition cost in the same units.
2. Finite-sample continuum certificate (sharpen the T45 mesh allowance) and response drift /
   learning after release.
3. Independent empirical data (memo Step 2 source card and prereg) remains the binding gate;
   no empirical validation is claimed here.

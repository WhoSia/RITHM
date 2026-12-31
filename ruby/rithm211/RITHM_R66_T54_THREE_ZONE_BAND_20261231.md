# RITHM-2.11 R66-T54 — Honest Finite-Sample Band for the Truncated-Moment SD, Three-Zone Gate and Selection-Aware rho_hat on the Continuous rho Scan

2026-12-31 KST. OPEN; synthetic theory, no participant data. Base `main` `9fb07f3`; prereg
`RITHM_R66_T54_THREE_ZONE_BAND_PREREG_20261231.md` committed as `5c71b08` before the
confirmatory run. Parent T53 §G, T52, T51, T50. Labels: FACT, COMPUTATIONAL, INFERENCE.

## A. Question and frozen objects (FACT)

T53's E5 (gate s_hat <= c = 0.15, then the (m1, u) boundary anchor on every branch) cut the
T52 rho = 1/2 loss but paid at rho = 1/4 (.00286 vs E3 .00203 at H M = 10000 n = 2000).
T54 tests the DeepSeek 1R/2R proposals: a 1-Lipschitz conservative finite-sample band for
the truncated-moment s_hat, an n^{-1/2}-scaled three-zone gate (E7) with a calibrated
c_n(s_hat), and selection-aware rho_hat rules (E8 beta shrink toward E3, E9 one-SE
abstain). Frozen: worlds H/K, (m1, m2) = (2/5, 19/100), u = 4 / 35/11, baseline 33/20,
rho*_H = 0.3563377855762418, E0..E6, seed 20261232, T = 40 + 2 burn-in, M in {2000, 10000}
with 600 / 300 replicates, n in {200, 2000, 20000}. Scan: H rho in {0, 1/8, 1/4, 3/8, 1/2,
3/4, 9/10, 1} (8), K rho in {0, 1/2} -> 60 cells (48 H + 12 K); the 36 T53 cells are a
subset. At rho = 1 the z process is frozen and the exact stationary system is singular; the
exact cost is the w-mixture of the frozen-z costs: H 2333/1280 = 1.82265625, K 66284/36125 =
1.8348512110726645 (equal to the rho -> 1- limit). The kernel guard requires rho < 1, so
the six rho = 1 cells use the pure-Ruby T50 simulator in both runs.

## B. The honest band (COMPUTATIONAL)

With g(L) = (mu - nu)/2 + max(nu - mu^2, 0) and s_hat = sqrt(g/(n s^2)): max(., 0) is
1-Lipschitz, so |g(L') - g(L)| <= |mu' - mu|/2 + |nu' - nu|/2 + |(nu' - mu'^2) - (nu - mu^2)|.
The Lipschitz box band (R66T54Band.lip_band) takes the max of that bound over the 8 corners
of (m1 +- d1, m2 +- d2, u +- s_hat) with the cell's measured d1 = SD(m_hat1), d2 = SD(m_hat2),
and returns [lo, hi] = sqrt(max(g -+ D, 0)/(n s^2)), half-width w = (hi - lo)/2. Comparison
groups: the normal-SD formula s_hat/sqrt(2(n-1)) and the reset-only 4th-moment delta SE
(X = sw/(2s), sw ~ Binomial(2, s/q); E[X] = mu/s, E[X^2] = (mu+nu)/(2 s^2),
E[X^3] = ((mu-nu)/4 + nu)/s^3, E[X^4] = ((mu-nu)/8 + nu)/s^4; SE = sqrt((m4 - var^2)/n)/
(2 sqrt(var) sqrt(n))). H M = 10000, rho = 1/4 (COMPUTATIONAL):

| n | s_mean | emp SD(s_hat) | normal formula | reset delta SE | w_lip mean | emp/normal | emp/reset | w/emp | min abs(s-c)/w |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 200 | .29006 | .0137 | .0144 | .0083 | .0967 | 0.83-0.86 | 1.66 | 7.1 | 0.60 |
| 2000 | .09266 | .00214 | .00147 | .00079 | .02487 | 1.46 | 2.70 | 11.6 | 1.33 |
| 20000 | .02932 | .00052 | .00015 | .00008 | .00733 | 3.44 | 6.38 | 14.3 | 9.33 |

Over all 48 cells with n >= 2000 the empirical SD of s_hat is 1.36-14.34x the normal-SD
formula and 1.74-23.0x the reset-only delta SE; the Lipschitz box is 9.46-25.5x the
empirical SD. At n = 200 the normal formula is comparable to the empirical SD (0.829-1.543x).
The normal-SD formula is the wrong model for this estimator and the reset-only delta SE
misses the law-estimation noise (d1, d2 are fixed in n while s_hat ~ n^{-1/2}); the box band
is conservative, as advertised.

## C. Confirmatory simulation (COMPUTATIONAL)

H M = 10000, n = 2000, regret (E5 = E7(0,0); E3 arms; abstain rows in parentheses):

| rho | right | E0 | E2 | E3 | E5 | E7(2,2) | E7(3,3) | E8(.5) | E9(1.0) |
|---:|:--:|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 | T | 0 | .00306 | 0 | 0 | 0 (68) | 0 (224) | 0 | 0 |
| 1/8 | T | .00040 | .00837 | .00060 | .00060 | .00060 (86) | .00060 (214) | .00060 | .00060 |
| 1/4 | T | .00203 | .00774 | .00203 | .00286 | .00286 (102) | .00276 (225) | .00230 | .00203 |
| 3/8 | F | .00216 | .00218 | .00276 | .00237 | .00237 (120) | .00249 (230) | .00255 | .00273 |
| 1/2 | F | .00113 | .00691 | .00767 | .00289 | .00289 (150) | .00402 (235) | .00453 | .00704 |
| 3/4 | F | 0 | .00035 | .00035 | 0 | 0 (172) | 0 (253) | 0 | 0 |
| 9/10, 1 | F | 0 | 0 | 0 | 0 | 0 (190/245) | 0 (263/277) | 0 | 0 |

H M = 10000, n = 20000: rho 0 / 1/8 / 1/4 / 3/8 / 1/2 / 3/4 / 9/10 / 1 ->
E0 0/.00020/.00304/.00208/.00239/0/0/0; E2 .00336/.00718/.00783/.00221/.00830/.00070/0/0;
E3 0/.00020/.00258/.00265/.00880/.00070/0/0; E5 0/.00020/.00286/.00210/.00327/0/0/0;
E8(.5) 0/.00020/.00267/.00240/.00629/0/0/0; E9(1.0) 0/.00020/.00258/.00262/.00855/.00070/0/0;
E7 abstain = 0 in all arms.

H M = 2000, n = 2000 (G = 50, wide band): rho 0: E5 .00275, E3 .00290, E7(1,1) .00260
(326/600 abstain); 1/4: .00755 / .00654 / .00723 (341); 1/2: .00937 / .01408 / .01006 (353);
3/4: .00296 / .01410 / .00522 (382); 9/10: .00073 / .01089 / .00218 (425); 1: .00115 /
.01151 / .00374 (448). H M = 2000, n = 20000: abstain 0 for kappa_high <= 3 (kappa_high = 5
abstains up to 91 rows at rho = 1).

Negative controls. K: every cell with n >= 2000 has p_release = 0 and regret = 0 in all 24
arms; K n = 200: E7(0,0) = E2 (.00550 / .00127 at M = 2000; .00687 / .00036 at M = 10000).
H n = 200 (16 cells) and K n = 200 (4): E7(0,0) equals E2 exactly in all 20 cells; the
calibrated threshold c_n changes 0 gate decisions in all 60 cells (kappa 1, 2, 3, 5). But at
M = 2000, n = 200 the box band straddles c: E7(1,1) abstains 443-585 of 600 rows and sends
them to the ungated E3 law, so E7(1,1) differs from E2 in all 8 H cells and is worse in 5
(rho 3/8, 1/2, 3/4, 9/10, 1: e.g. .01421 vs .01006 at rho = 1/2) - abstain -> E3 loses the
n = 200 safety.

## D. Pre-registered predictions (verdicts)

- P1 PASS. 36 T53 cells reproduce `R66_T53_RESULTS.json` exactly (0 mismatches over all
  inherited fields incl. diag, branch, threshold, t53); 60 cells; H rho = 1 exact cost
  1.82265625. (Note: the K rho = 1 value in the prereg is not a scan cell - K scan is
  {0, 1/2} - and is verified by R66T54Design.limit_cost(K) = 66284/36125 = 1.8348512111.)
- P2 PARTIALLY REFUTED. (a) normal_ratio >= 1.25 in all n >= 2000 cells: PASS (min 1.36);
  (b) reset-only delta SE < empirical SD: PASS (min ratio 1.74); (c) w_lip >= 5x empirical
  SD: PASS (min 9.46); (d) n = 200 normal formula within 1.5x: REFUTED (range 0.829-1.543,
  max at H M = 2000 rho = 1).
- P3 PASS. cn_changed = 0 in all 60 cells for kappa 1, 2, 3, 5.
- P4 PASS. M = 10000 n = 20000 (all 10 cells): abstain 0 in all 15 arms; M = 2000 n = 20000:
  abstain 0 for kappa_high <= 3; H M = 10000
  n = 2000: abstain 0 for kappa_high <= 1/2, > 0 for every kappa_high >= 2 arm (68-245 of
  300 H rows), kappa_high = 1 abstains only at rho 3/4 (2), 9/10 (18), 1 (179); H M = 2000
  n = 2000: abstain > 0 at (1,1) (326-448).
- P5 PASS (core question: no Pareto win). At H M = 10000 n = 2000, none of the 24 arms has
  regret(1/4) <= .00215 (= E3 .00203 + .15 x (E5 - E3)) and regret(1/2) <= .00289 (= E5).
  The frontier: E5 .00286/.00289; E8(.25) .00239/.00390; E8(.5) .00230/.00453; E8(.75)
  .00212/.00654; E9(.5) .00221/.00465; E7(3,3) .00276/.00402; E7(5,5) = E8(1) .00203/.00767.
- P6 PASS. Symmetric kappa 1/4 regret .00286 (kappa <= 2) -> .00276 (3) -> .00203 (5), 1/2
  regret .00289 -> .00402 -> .00767 (non-decreasing); E8 beta 0 -> 1: 1/4 .00286, .00239,
  .00230, .00212, .00203; 1/2 .00289, .00390, .00453, .00654, .00767; E8(0) = E5 in all 60
  cells; E8(1) = E3 (.00203 / .00767).
- P7 PARTIALLY REFUTED. (a) rho = 3/8: all four regrets in [0.0015, 0.003] and E3 highest
  PASS, but E2 is not the lowest (n = 2000: E0 .00216 < E2 .00218; n = 20000: E0 .00208 <
  E5 .00210 < E2 .00221); (b) rho 9/10 and 1: E0 = E3 = E5 = 0 PASS; rho 3/4: E0 = E5 = 0
  but E3 = .00035 (n = 2000) and .00070 (n = 20000) -> REFUTED for E3; (c) rho = 1/8:
  E0/E3/E5 <= .0006 and E2 >= .004 PASS (.00040/.00060/.00060 vs .00837 at n = 2000).
- P8 PASS. (a) K n >= 2000: p_release = 0 and regret = 0 in every arm (48 cells x arms);
  (b) n = 200: E7(0,0) equals E2 exactly in all 20 cells (16 H + 4 K; the prereg said 16,
  counting H only); (c) H M = 2000 n = 200: abstain > half in all 8 rho cells (443-585 of
  600), E7(1,1) differs from E2 in all 8 and is worse in 5 (>= 3 as predicted).

## E. Reading (INFERENCE)

- The band is measurable and the normal formula is the wrong model: at n >= 2000 the
  empirical SD of s_hat is 1.4-14.3x s_hat/sqrt(2(n-1)) and 1.7-23x the reset-only delta SE,
  because the law-estimation noise (d1, d2 fixed in n) dominates at large n. The 1-Lipschitz
  box is conservative (9.5-25.5x the empirical SD) and is what makes the abstain zone open.
- The band is inert at the T53 threshold: at n = 2000/20000 c = 0.15 is 0.8-9.3 w_lip away
  from s_hat, so the kappa grid <= 2 (n = 2000) and <= 5 (n = 20000) changes nothing and the
  calibrated c_n changes zero decisions in all 60 cells. s_hat ~ sqrt(18/n) for every row, so
  the gate is a step function of n with n* = 18/c^2 = 800, not a per-row selector.
- Where the band bites (kappa_high >= 2 at n = 2000, any kappa >= 1 at M = 2000) abstain
  sends rows to the ungated E3 law. That walks the E3-E5 trade-off: rho = 1/4 improves
  (.00286 -> .00276 at kappa = 3) while rho = 1/2 degrades (.00289 -> .00402); at M = 2000
  n = 200 it also loses the T53 n = 200 safety (E7(1,1) worse than E2 in 5 of 8 cells).
- Selection-aware rho_hat: the E8 beta shrink and the E9 one-SE abstain trace the same
  frontier (E8 .25/.5/.75/1 .00239/.00230/.00212/.00203 at 1/4 against .00390/.00453/.00654/
  .00767 at 1/2). No arm beats the {E3, E5} pair. Answer to the core question: NO - no T54
  mechanism brings rho = 1/4 to E3's .00203 while keeping E5's rho = 1/2 .00289; the best
  compromise E8(.25) = E9(.25) is .00239/.00390 (-16% at 1/4, +35% at 1/2 vs E5).
- Why: the rows where E3 and E5 disagree are interior rows with t5 <= rho_hat < t3. Their
  rho_hat is <= .35 at rho = 1/4 and >= .34 at rho = 1/2 (dev seed), so rho_hat carries the
  signal, but the per-row thresholds are noisy (t5 mean .342, t3 mean .401, sd .06 at
  n = 2000, against rho*_H = .3563) and the noise-free fixed threshold E0 is .00203/.00113.
  The gap is estimator noise, not a gate boundary; a gate on s_hat is blind to rho.
- Scan boundary conditions: at rho = 3/8 (just above rho*_H, miss .00487) every arm is wrong
  on ~40-55% of rows and E0/E5/E2 beat E3; at rho = 9/10 and 1 all arms are 0 at M = 10000.

## F. Scope and non-claims

Synthetic; worlds H and K only; two-point laws; dose-1 resets; 60 cells, one seed (the
public T53 streams reused - paired, not independent); the box band uses cell-level measured
d1, d2 and E9 uses the cell empirical s_rho (design diagnostics, not per-row plug-ins); the
rho = 1 cost is the frozen-z mixture limit; diagnostics exploratory; no empirical data, no
causal or welfare claim; 2.11 OPEN, all HOLDs remain.

## G. Reproduction

```
ruby ruby/rithm211/r66_t54_study.rb                     # Rust kernel rithm_t51_cell, 88 s
RITHM_KERNELS=0 ruby ruby/rithm211/r66_t54_study.rb    # pure-Ruby fallback, 237 s
ruby ruby/rithm211/test_r66_t54_three_zone.rb          # 6 tests, 860 assertions
ruby ruby/bin/rithm verify                             # 12/12 suites including T54
cd rust/rithm-kernels && cargo test --release --offline && cargo clippy --all-targets -- -D warnings
```
R66_T54_RESULTS.json sha256 3805b49fbc73fad12d0981cd0a0c6159dc5280ef3c274ffed62db60e35f2c29f
(kernel and pure-Ruby runs byte-identical). No kernel export added: the hot loop is the
unchanged T51 simulator `rithm_t51_cell` (pure-Ruby fallback only for rho = 1); Rust 17
tests passed, clippy clean (crate unchanged). Python 29 regression tests (T45-T49) OK;
Python +0 B.

## H. Next steps

1. The remaining rho = 1/4 gap is estimator noise, not a gate problem: rho_hat noise
   (SD .07-.10 at M = 10000) and per-row threshold noise (SD .06 at n = 2000). A joint
   noise model or shrinkage with design-level priors is the only lever left on synthetic data.
2. Judge any future arm against the oracle E0 frontier (.00203/.00113 at n = 2000), not
   only against E5; the T52 threshold mix and the E8/E9 grids are one and the same trade-off.
3. Empirical data and response drift remain the binding gates.

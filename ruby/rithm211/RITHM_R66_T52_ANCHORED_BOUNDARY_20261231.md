# RITHM-2.11 R66-T52 — Reset-Anchored Boundary Fit for the Combined Fiber Estimator: Using the Reset Moment on the Projected Branch

2026-12-31 KST. OPEN; synthetic theory, no participant data. Base `main` `026501a`; prereg
`RITHM_R66_T52_ANCHORED_BOUNDARY_PREREG_20261231.md` committed as `3270b6f` before the
confirmatory run. Parent T51 §D/scope, T50 §G.1, T49; T48/T47/T46/T45/T43 fiber. Labels:
FACT, COMPUTATIONAL, INFERENCE.

## A. Question and frozen objects (FACT)
T51 showed the H-side floor is baseline-moment noise at every n and that E2's boundary
projection only partly removes it: on the projected branch (q1 < s, u_hat > u_B(m1, m2)) E2
sets q1 = s and re-solves (q2, w) from the noisy baseline moments, dropping u_hat. T52
anchors that boundary law on the reset moment u instead: E3 fits (m1, u), E4 fits (m2, u):
  E3: q2 = (m1 - s)/(1 - s u), a = (m1 - s)/(q2 - s), w = 1 - a
  E4: x = (m2 - s^2)/(1 - s u), q2 = (-s + sqrt(s^2 + 4 x))/2, a = (m2 - s^2)/((q2 - s)(q2 + s))
accepted when 1 - s u > 0, s < q2 <= 1 and 0 <= a <= 1, law [[s, 1 - a], [q2, a]]; every
failure falls back to E2 exactly. All other cases (feasible interior solution, no
unconstrained solution) are E2/T49 unchanged; worlds H/K, moments, rho*_H =
0.3563377855762418, E0/E1/E2/O1/O2/O3 and T51's 36 cells, seed 20261232 streams are frozen.
Exact facts at the exact moments (2/5, 19/100): b13 = b23 = H (q2 = 1/2, w = 1/4); feasible u
in [5/2, 7] (E3) and [2.2941573387, 92/11] (E4). E3/E4 keep T51's rho = 0 and 1/4 release
regions in u and open high-u release bands at rho = 1/2 and 9/10 that E2 lacks: E3
[4.2547692281, 7) and [5.4377127882, 7); E4 [4.2267125199, 8.3636363636) and
[5.1404655489, 8.3636363636).

## B. Confirmatory simulation (COMPUTATIONAL)
Seed 20261232, T = 40 (+2 burn-in), 600 (M = 2000) / 300 (M = 10000) replicates per cell, same
rows as T51 (E0/E1/E2/O1/O2 and diag equal `R66_T51_RESULTS.json` exactly). M = 10000,
P(release) / regret:

| world | rho | n | E1 | E2 | E3 | E4 |
|---|---:|---:|---|---|---|---|
| H | 0 | 200 | 0.900/0.00917 | 0.920/0.00733 | 0.957/0.00397 | 0.957/0.00397 |
| H | 0 | 2000 | 0.923/0.00703 | 0.967/0.00306 | 1.000/0.00000 | 1.000/0.00000 |
| H | 0 | 20000 | 0.943/0.00519 | 0.963/0.00336 | 1.000/0.00000 | 1.000/0.00000 |
| H | 1/4 | 200 | 0.593/0.01124 | 0.637/0.01004 | 0.790/0.00580 | 0.790/0.00580 |
| H | 1/4 | 2000 | 0.683/0.00875 | 0.720/0.00774 | 0.927/0.00203 | 0.927/0.00203 |
| H | 1/4 | 20000 | 0.693/0.00847 | 0.717/0.00783 | 0.907/0.00258 | 0.927/0.00203 |
| H | 1/2 | 200 | 0.130/0.00490 | 0.137/0.00515 | 0.270/0.01018 | 0.280/0.01056 |
| H | 1/2 | 2000 | 0.180/0.00679 | 0.183/0.00691 | 0.203/0.00767 | 0.223/0.00842 |
| H | 1/2 | 20000 | 0.220/0.00830 | 0.220/0.00830 | 0.233/0.00880 | 0.233/0.00880 |
| H | 9/10 | 200 | 0/0.00000 | 0/0.00000 | 0.007/0.00097 | 0.007/0.00097 |
| H | 9/10 | 2000, 20000 | 0/0.00000 | 0/0.00000 | 0/0.00000 | 0/0.00000 |
| K | 0, 1/2 | 2000, 20000 | 0/0.00000 | 0/0.00000 | 0/0.00000 | 0/0.00000 |

M = 2000 regret, n = 2000 / 20000 (P(release) and K n = 200 cells in the results JSON):
H rho = 0: E1 .02398/.02658, E2 .02093/.02368, E3 .00290/.00229, E4 .00244/.00199;
rho = 1/4: E1 .01239/.01253, E2 .01183/.01207, E3 .00654/.00737, E4 .00626/.00677;
rho = 1/2: E1 .01282/.01131, E2 .01289/.01144, E3 .01408/.01308, E4 .01452/.01345;
rho = 9/10: E1 .01089/.01113, E2 .01089/.01113, E3 .01089/.01137, E4 .01089/.01137.
K n = 200: unchanged at M = 10000; M = 2000 rho = 0 E2 .00550 -> E3 .00608 / E4 .00628.

## C. Pre-registered predictions (verdicts)
- P1 PASS. All 36 cells' rho_sd_sqrtM, O3 disagreements, E0/E1/E2/O1/O2 p_release, p_wrong,
  regret, projected and diag fields equal `R66_T51_RESULTS.json` (0 mismatches).
- P2 PASS. H M = 10000 mean E3 regret over rho {0, 1/4, 1/2}: .0032318 at n = 2000 (bound
  .0044266; E2 .0059022) and .0037931 at n = 20000 (bound .0048718; E2 .0064957); E4
  .0034832 / .0036089.
- P3 PASS. H M = 10000 E3: rho = 0 .00000/.00000 (bounds .0015276/.0016804); rho = 1/4
  .00203/.00258 (bounds .0058024/.0058714); rho = 1/2 .00767/.00880 (bounds .0089147/
  .0102976); rho = 9/10 0 (bound .001).
- P4 PASS. H M = 2000 mean E3 .0078408 at n = 2000 (bound .0114125) and .0075782 at n = 20000
  (bound .0117961); E4 .0077427/.0074025; rho = 0 E3 .00290/.00229 <= .0104643/.0118392.
- P5 PASS (K negative control). All eight K cells with n in {2000, 20000}: E3 and E4
  p_release 0, regret 0.
- P6 PASS (n = 200 negative control). H rho = 1/2, n = 200: E3 .01018 vs E2 .00515
  (M = 10000), .01421 vs .01006 (M = 2000); E4 .01056/.01484.
- P7 PASS (diagnostic). H M = 10000 boundary law-only wrong counts: rho = 1/4, n = 2000 E2
  70/151 (46.4%) vs E3 2/151 (1.3%); n = 20000 E2 73/141 (51.8%) vs E3 0/141; rho = 0,
  n = 2000 E2 9/155 (5.8%) vs E3 0; n = 20000 E2 9/139 (6.5%) vs E3 0.

## D. Reading (INFERENCE)
- The E2 boundary branch is selection-biased. Conditioning on u_hat > u_B(m1, m2) leaves E2's
  boundary law with release threshold rho* mean .246 (SD .082) at H M = 10000 rho = 0
  n = 20000 and .233 at rho = 1/4 (exact rho*_H = .3563), so its law alone says "no release"
  on 46-52% of boundary rows at rho = 1/4. Anchoring on u recovers the threshold: E3 .358
  (SD .022) / E4 .369, n = 2000 .376, and 0-2 law-only wrong rows.
- The T51 H floor falls where the anchor acts. Mean regret over rho {0, 1/4, 1/2} at M = 10000
  E2 -> E3: .00590 -> .00323 (n = 2000) and .00650 -> .00379 (n = 20000), -45% / -42%; at
  M = 2000 .01522 -> .00784 and .01573 -> .00758, -48% / -52% (E4 slightly lower still).
  rho = 0 errors vanish at n >= 2000 (E3 = 0 = O1); rho = 1/4 falls 74% / 67% at M = 10000
  (.00774 -> .00203; .00783 -> .00258) and 45% / 39% at M = 2000.
- Trade-off: at rho = 1/2 E3 adds +.0008 (n = 2000) and +.0005 (n = 20000) at M = 10000 and
  +.0012/+.0016 at M = 2000, and at n = 200 the exact high-u band fires: rho = 1/2 regret
  .00515 -> .01018 (M = 10000) and .01006 -> .01421 (M = 2000). The anchor needs n >= 2000.
- What still binds after E3: at H M = 10000 rho = 1/2, 54-65 of the 55-70 wrong decisions are
  in the non-projection branch (E2 = E3 there); at rho = 1/4 the residue (13-26 boundary
  wrong at M = 10000) is rho_hat noise on boundary rows whose conditional mean is shifted up
  by the same selection (mean rho_hat .2763 at rho = 1/4, n = 20000). The anchor fit was
  feasible on every boundary row (0 fallbacks in 36 cells).

## E. Scope and non-claims
Synthetic; worlds H and K only; two-point laws; dose-1 resets; 36 cells, one seed; O1/O2/O3
oracle diagnostics; threshold and branch diagnostics exploratory; no empirical data, no
causal or welfare claim; 2.11 OPEN, all HOLDs remain.

## F. Reproduction
```
ruby ruby/rithm211/r66_t52_study.rb                     # Rust kernel rithm_t51_cell, 28 s
RITHM_KERNELS=0 ruby ruby/rithm211/r66_t52_study.rb    # pure-Ruby fallback, 182 s
ruby ruby/rithm211/test_r66_t52_anchor.rb               # 7 tests, 878 assertions
ruby ruby/bin/rithm verify                             # 10/10 suites including T52
cd rust/rithm-kernels && cargo test --release --offline && cargo clippy --all-targets -- -D warnings
```
R66_T52_RESULTS.json sha256 ec3f94da56ed26d960db49c9f0049b5d2ec3f7c4d9e8c1e90b6685a4832e586a
(kernel and pure-Ruby runs byte-identical). T52 adds no kernel export: its hot loop is the
unchanged T51 simulator, served by the std-only Rust `rithm_t51_cell` (24.85x, exact parity
on `t51_cell_n20000_reps100`, 1239.04 ms -> 49.86 ms); Rust 17 tests passed, clippy clean.

## G. Next steps
1. The interior (non-projection) branch is now the binding error source at rho = 1/2:
   unconstrained law from noisy (m1, m2, u) with 54-65 wrong of 55-70. A joint
   moment-weighted fit there (T50 §G.1) is the next tractable target.
2. The rho = 1/4 residue is conditional rho_hat selection noise, not law bias: a joint
   (law, rho) decision rule or a selection-aware rho_hat correction.
3. An adaptive anchor rule (use u only when an estimated SD(u_hat) is below the baseline
   boundary noise) would keep the n >= 2000 gains without the n = 200 false band.
4. Independent empirical data and response drift remain the binding gates.

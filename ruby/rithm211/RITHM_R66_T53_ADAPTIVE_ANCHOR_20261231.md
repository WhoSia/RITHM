# RITHM-2.11 R66-T53 — Adaptive Boundary-Priority Anchor for the Combined Fiber Estimator: Estimated-SD Gate and Interior-Branch Anchor

2026-12-31 KST. OPEN; synthetic theory, no participant data. Base `main` `74fe6f3`; prereg
`RITHM_R66_T53_ADAPTIVE_ANCHOR_PREREG_20261231.md` committed as `719e1fd` before the
confirmatory run. Parent T52 §D/§G, T51, T50 §G.1, T49; T48/T47/T46/T45/T43 fiber. Labels:
FACT, COMPUTATIONAL, INFERENCE.

## A. Question and frozen objects (FACT)
T52's anchored boundary fit E3 cut the H-side floor but left two costs: at rho = 1/2 E3 lost
+.0005 to +.0016 to E2 through a noisy anchored threshold and a high-u false release band,
and at n = 200 (SD(u_hat) ~ 0.3) the band fired (.00515 -> .01018 at H M = 10000 rho = 1/2);
54-65 of the remaining rho = 1/2 errors sat on the non-projection interior branch where
E3 = E2. T53 asks whether an estimated-SD gate (return to E2 when the anchor is too noisy)
plus a boundary-priority anchored fit on the interior branch (E5) removes both costs, with
a gated T52 anchor E6 as the contrast.

Frozen: worlds H/K, (m1, m2) = (2/5, 19/100), u = 4 / 35/11, baseline cost 33/20, rho*_H =
0.3563377855762418, E0/E1/E2/O1/O2/O3, T52 E3/E4, the T51/T52 36 cells and seed 20261232.
New, with s = 1/10 and a law (qs, ws): p_i = s/q_i, mu = sum w_i p_i, nu = sum w_i p_i^2,
  s_hat^2 = [ (mu - nu)/2 + max(nu - mu^2, 0) ] / (n s^2),   gate g = 1 iff s_hat <= 0.15.
E5: L2 = E2(m1, m2, u); if g(L2, n) = 0 return L2; else return A = boundary_from_m1_u(m1, u)
(T52 E3 anchor) when feasible, else L2 - on every branch, projection and interior alike.
E6: if g(L2, n) = 0 return L2; else return E3.
Exact facts: A = H at u = 4 (q2 = 1/2, w = 1/4, threshold rho*_H); at K u = 35/11
A = [[1/10, 11/25], [2/17, 15/17]] with cost 1.735871 > 33/20 at rho = 0 (empty exact
region); s_hat at the exact laws is H .30/.094868/.030 and K .245833/.077739/.024583 at
n = 200/2000/20000 (gate closed at 200, open at n >= 2000); exact-moment E5 regions in u
at H: rho 0 [3.5556, inf), 1/4 [3.8442, inf), 1/2 [4.2548, 7], 9/10 [5.4377, 7].

## B. Confirmatory simulation (COMPUTATIONAL)
Seed 20261232, T = 40 (+2 burn-in), 600 (M = 2000) / 300 (M = 10000) replicates, the T52
rows reused (E0..E4, diag, branch and threshold equal `R66_T52_RESULTS.json` exactly;
P1 0 mismatches). M = 10000, P(release) / regret:

| world | rho | n | E2 | E3 | E5 | E6 |
|---|---:|---:|---|---|---|---|
| H | 0 | 200 | 0.920/0.00733 | 0.957/0.00397 | 0.920/0.00733 | 0.920/0.00733 |
| H | 0 | 2000 | 0.967/0.00306 | 1.000/0.00000 | 1.000/0.00000 | 1.000/0.00000 |
| H | 0 | 20000 | 0.963/0.00336 | 1.000/0.00000 | 1.000/0.00000 | 1.000/0.00000 |
| H | 1/4 | 200 | 0.637/0.01004 | 0.790/0.00580 | 0.637/0.01004 | 0.637/0.01004 |
| H | 1/4 | 2000 | 0.720/0.00774 | 0.927/0.00203 | 0.897/0.00286 | 0.927/0.00203 |
| H | 1/4 | 20000 | 0.717/0.00783 | 0.907/0.00258 | 0.897/0.00286 | 0.907/0.00258 |
| H | 1/2 | 200 | 0.137/0.00515 | 0.270/0.01018 | 0.137/0.00515 | 0.137/0.00515 |
| H | 1/2 | 2000 | 0.183/0.00691 | 0.203/0.00767 | 0.077/0.00289 | 0.203/0.00767 |
| H | 1/2 | 20000 | 0.220/0.00830 | 0.233/0.00880 | 0.087/0.00327 | 0.233/0.00880 |
| H | 9/10 | 200 | 0/0.00000 | 0.007/0.00097 | 0/0.00000 | 0/0.00000 |
| H | 9/10 | 2000, 20000 | 0/0.00000 | 0/0.00000 | 0/0.00000 | 0/0.00000 |
| K | 0, 1/2 | 2000, 20000 | 0/0.00000 | 0/0.00000 | 0/0.00000 | 0/0.00000 |

M = 2000 regret at n = 2000 / 20000 (E6 = E3 there; n = 200 cells E5 = E6 = E2):
H rho = 0: E2 .02093/.02368, E3 .00290/.00229, E5 .00275/.00183;
rho = 1/4: E2 .01183/.01207, E3 .00654/.00737, E5 .00755/.00852;
rho = 1/2: E2 .01289/.01144, E3 .01408/.01308, E5 .00937/.00811;
rho = 9/10: E2 .01089/.01113, E3 .01089/.01137, E5 .00073/.00121.
H n = 200 regret (rho 0, 1/4, 1/2, 9/10): E2 = E5 = E6 .02765/.01382/.01006/.00799.
K n = 200: E2 = E5 = E6 .00550 (rho 0) and .00127 (rho 1/2) at M = 2000; .00687/.00036 at
M = 10000. Gate open: 0 rows in all 12 n = 200 cells, every row (300/600) in the 24 cells
with n >= 2000. Interior-anchored rows at H M = 10000 rho = 1/2: 152 (n = 2000) and 161
(n = 20000) of 300.

## C. Pre-registered predictions (verdicts)
- P1 PASS. All 36 cells' T52 fields (rho_sd_sqrtM, O3 disagreements, E0/E1/E2/O1/O2/E3/E4,
  diag, branch, threshold) equal `R66_T52_RESULTS.json` exactly (0 mismatches).
- P2 PASS (n = 200 gate returns to E2). All 12 n = 200 cells: gate_open 0, E5 and E6 equal
  E2 exactly (H M = 10000 rho = 1/2 .00515, not E3's .01018).
- P3 PASS (rho = 1/2 loss resolved; gate alone is not enough). (a) E5 regret <= 0.85 x E2 in
  all four H rho = 1/2 n >= 2000 cells: M = 10000 .00289/.00327 vs bounds .0058775/.0070530
  (ratio .42/.39); M = 2000 .00937/.00811 vs .0109535/.0097246 (.73/.71). (b) E6 = E3 there
  .00767/.00880/.01408/.01308 >= E2 .00691/.00830/.01289/.01144.
- P4 PASS (H M = 10000 floor below E3). Mean E5 regret over rho {0, 1/4, 1/2}: .0019156 at
  n = 2000 (bound .0029511; E2 .0059022; E3 .0032318) and .0020413 at n = 20000 (bound
  .0032478; E2 .0064957; E3 .0037931): -68% / -69% vs E2 and -41% / -46% vs E3.
- P5 PASS (E3-superior region retained). All eight H cells with rho in {0, 1/4}, n >= 2000:
  E5 <= 0.80 x E2 (M = 10000 rho 0 0/0; rho 1/4 .00286/.00286; M = 2000 rho 0
  .00275/.00183; rho 1/4 .00755/.00852 vs bounds .00947/.00965; largest ratio .706).
- P6 PASS (negative controls). All eight K cells with n >= 2000: E5 p_release 0, regret 0.
  H rho = 9/10: E5 0/0 at M = 10000; .00073/.00121 at M = 2000 (<= .5 x E2).
- P7 PASS (boundary-condition crossover, H M = 10000). rho = 1/2: E5 wrong 23 < E3 61
  (n = 2000), 26 < 70 (n = 20000). rho = 1/4: E3 .00203 < E5 .00286 and E3 .00258 < E5
  .00286: E3 stays strictly better where the interior anchor pays its small price.

## D. Reading (INFERENCE)
- The interior branch was the binding rho = 1/2 error mass (T52: 54-65 wrong at M = 10000).
  On those rows the unconstrained (m1, m2, u) law has an upward-biased threshold and shares
  m2 with rho_hat: a high m2 inflates v_hat (lower rho_hat) and raises the law's implied
  threshold at once, so the plug-in release rule fires. E5 replaces that law with the (m1, u)
  anchored boundary law: interior-branch wrong falls 54 -> 16 (n = 2000) and 65 -> 21
  (n = 20000) while the boundary branch keeps E3's 7 / 5 wrong. E5 <= E2 in every one of the
  24 H cells with n >= 2000.
- The gate is a clean boundary condition: at n = 200 s_hat ~ 0.21-0.31 closes it and E5 is
  literally E2; at n >= 2000 s_hat ~ 0.02-0.10 opens it and the anchor is used on every row.
- The price of boundary priority is rho = 1/4: the interior anchor's threshold sits a little
  below rho*_H (interior-branch wrong 9 -> 18 at n = 2000, 2 -> 5 at n = 20000), so E3 stays
  strictly better at rho = 1/4 (P7b) while E5 is better at rho = 1/2 (P7a). At rho = 9/10,
  M = 2000 E5 also removes the E2/E3 interior false releases (.01089 -> .00073).
- Under K the anchored boundary law A = [[1/10, 11/25], [2/17, 15/17]] has no release
  region at the exact moments (cost 1.736 > 1.65 at rho = 0), and no K row with n >= 2000
  releases: the interior anchor does not break the negative control.

## E. Scope and non-claims
Synthetic; worlds H and K only; two-point laws; dose-1 resets; 36 cells, one seed (reused
from the public T52 streams - paired, not independent); O1/O2/O3 oracle diagnostics; gate
constant c = 0.15 and one anchor (m1, u) frozen by the prereg; diagnostics exploratory; no
empirical data, no causal or welfare claim; 2.11 OPEN, all HOLDs remain.

## F. Reproduction
```
ruby ruby/rithm211/r66_t53_study.rb                     # Rust kernel rithm_t51_cell, 27 s
RITHM_KERNELS=0 ruby ruby/rithm211/r66_t53_study.rb    # pure-Ruby fallback, 121 s
ruby ruby/rithm211/test_r66_t53_adaptive.rb            # 6 tests, 761 assertions
ruby ruby/bin/rithm verify                             # 11/11 suites including T53
cd rust/rithm-kernels && cargo test --release --offline && cargo clippy --all-targets -- -D warnings
```
R66_T53_RESULTS.json sha256 6bc7dc03c7fb542c356911b040e3afb289df33108d59050ee3f194473157796c
(kernel and pure-Ruby runs byte-identical). T53 adds no kernel export: its hot loop is the
unchanged T51 simulator served by the std-only Rust `rithm_t51_cell` (re-run bench
`t51_cell_n20000_reps100` 624.76 ms -> 37.15 ms, 16.82x, exact parity); Rust 17 tests
passed, clippy clean (crate unchanged).

## G. Next steps
1. Joint (law, rho) fit: the remaining rho = 1/4 residue is rho_hat selection noise (T52)
   and the rho = 1/2 interior error is the m2-v/rho_hat coupling - a selection-aware rho_hat
   or joint decision rule is the next tractable target.
2. A threshold mix between the interior law and the (m1, u) anchor (dev-seed beta = 1/2)
   would balance rho = 1/4 and rho = 1/2 further; it was not preregistered here.
3. The gate could also use the (m2, u) anchor or a data-driven c; both were frozen out.
4. Independent empirical data and response drift remain the binding gates.

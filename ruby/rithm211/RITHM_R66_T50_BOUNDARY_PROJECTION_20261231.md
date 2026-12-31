# RITHM-2.11 R66-T50 — Oracle Decomposition and Boundary-Consistent Projection for the T49 Combined Fiber Estimator
2026-12-31 KST. OPEN; synthetic theory, no participant data. Base `main` `ad1e1b6`; prereg
`RITHM_R66_T50_BOUNDARY_PROJECTION_PREREG_20261231.md` committed as `1dfb01b` (P7 clarification
`582e6ee`) before the confirmatory run. Parent T49 §C/§E.3; T48/T47/T46/T45/T43 fiber. Labels:
FACT (exact rational), COMPUTATIONAL (fixed-seed simulation), INFERENCE.

## A. Question and frozen objects (FACT)
T49's E1 combined estimator (baseline m1, m2 plus dose-1 reset u) removed the K rho = 0 regret but cost
0.003-0.008 regret at H (M = 10000) and refuted P5. T49 §C attributed the loss to baseline (m1, m2)
noise and the q1 = s clipping, with "no oracle-(m1, m2) run was made". T50 ran that control (O1: true
m1, m2; O2: true u) and a boundary-consistent projection E2: if q1 < s, set q1 = s and re-solve
q2 = (m2 - s^2)/(m1 - s) - s, w = (q2 - m1)/(q2 - s) from the baseline moments (feasible solutions
and all other failures follow T49 unchanged).

| world | law | m1 | m2 | u | C_full(0) | C_full(1/2) |
|---|---:|---:|---:|---:|---:|---:|
| H | {1/10: 1/4, 1/2: 3/4} | 2/5 | 19/100 | 4 | 15599/10010 | 334151/197990 |
| K | {1/5: 3/7, 11/20: 4/7} | 2/5 | 19/100 | 35/11 | 1366396/799585 | 29461868/16752455 |

The boundary branch from the common (m1, m2) = (2/5, 19/100) returns world H exactly: baseline
moments alone pick the boundary law (T49 partial identification). rho*_H = 0.3563377855762418.

## B. Confirmatory simulation (COMPUTATIONAL)
Seed 20261232, native Ruby MT19937 (`Random.new`, fresh stream per cell), T = 40 scoring periods + 2
burn-in, M in {2000, 10000} (600 / 300 replicates), dose-1 reset n = 2000, worlds H and K. Entries
are P(release) / regret per deployment group-period; M = 10000:

| world | rho | C_full | right? | E0 | E1 (T49) | E2 (boundary) | O1 (oracle m1,m2) | O2 (oracle u) |
|---|---:|---:|:---:|---|---|---|---|---|
| H | 0.0 | 1.558342 | yes | 1.000 / 0.00000 | 0.923 / 0.00703 | 0.967 / 0.00306 | 1.000 / 0.00000 | 0.927 / 0.00672 |
| H | 0.25 | 1.622370 | yes | 0.927 / 0.00203 | 0.683 / 0.00875 | 0.720 / 0.00774 | 0.877 / 0.00341 | 0.697 / 0.00838 |
| H | 0.5 | 1.687717 | no | 0.030 / 0.00113 | 0.180 / 0.00679 | 0.183 / 0.00691 | 0.023 / 0.00088 | 0.177 / 0.00666 |
| H | 0.9 | 1.795193 | no | 0.000 / 0.00000 | 0.000 / 0.00000 | 0.000 / 0.00000 | 0.000 / 0.00000 | 0.000 / 0.00000 |
| K | 0.0 | 1.708881 | no | 1.000 / 0.05888 | 0.000 / 0.00000 | 0.000 / 0.00000 | 0.000 / 0.00000 | 0.000 / 0.00000 |
| K | 0.5 | 1.758660 | no | 0.053 / 0.00580 | 0.000 / 0.00000 | 0.000 / 0.00000 | 0.000 / 0.00000 | 0.000 / 0.00000 |

M = 2000 regret by estimator (last column E1 P(release)):

| world | rho | E0 | E1 | E2 | O1 | O2 | E1 P_rel |
|---|---:|---:|---:|---:|---:|---:|---:|
| H | 0.0 | 0.00168 | 0.02398 | 0.02093 | 0.00183 | 0.02383 | 0.738 |
| H | 0.25 | 0.00728 | 0.01239 | 0.01183 | 0.00824 | 0.01243 | 0.552 |
| H | 0.5 | 0.00880 | 0.01282 | 0.01289 | 0.00773 | 0.01320 | 0.340 |
| H | 0.9 | 0.00097 | 0.01089 | 0.01089 | 0.00073 | 0.01113 | 0.075 |
| K | 0.0 | 0.05721 | 0.00000 | 0.00000 | 0.00000 | 0.00000 | 0.000 |
| K | 0.5 | 0.02481 | 0.00000 | 0.00000 | 0.00000 | 0.00000 | 0.000 |

E1 = E2 projected fraction at M = 10000: H 0.517 / 0.503 / 0.493 / 0.497 at rho 0 / 1/4 / 1/2 / 9/10;
K 0.000 at rho = 0 and 0.007 at rho = 1/2. rho_hat SD*sqrt(M) at M = 10000: H 6.95 / 7.76 / 9.78 /
15.38 (T49: 6.55 / 8.37 / 9.95 / 15.97); K 6.83 / 9.80.

## C. Pre-registered predictions (verdicts)
- P1 PASS. H M = 10000 E1 regret .00703 / .00875 / .00679 >= .004 at rho 0 / 1/4 / 1/2, E1 - E0
  .00703 / .00672 / .00566 >= .003; K M = 10000 E0 P(release) 1.000 at rho = 0, E1 0.000 / 0.000.
- P2 PASS. O1 - E0 regret .00000 / .00138 / -.00025 <= .002; |P_O1 - P_E0| 0.000 / 0.050 / 0.0067
  <= .05; O1 / E1 regret 0.00 / 0.39 / 0.13 <= .6.
- P3 PASS. O2 / E1 regret 0.957 / 0.958 / 0.981 >= .7; |P_O2 - P_E1| .0033 / .0133 / .0033 <= .05.
- P4 PASS. K M = 10000 E2 P(release) 0.000 / 0.000 <= .05.
- P5 PASS. Mean E2 regret over H rho 0 / 1/4 / 1/2 = .00590 vs E1 .00752 (-21.5%); per-cell
  E2 - E1 = -.00397 / -.00101 / +.00013 (all <= +.002).
- P6 PASS. H M = 2000 E1 regret .02398 / .01239 / .01282 / .01089 >= .008 at every rho.
- P7 PASS. H cells: O3 vs E0 disagreements 0 in all 8 cells. K cells: O3 released in 0 replicates
  (O3-E0 disagreements 583 / 137 / 300 / 16 equal the E0 release counts of 600 / 600 / 300 / 300).

## D. Reading (INFERENCE)
- Attribution confirmed. O1 (true m1, m2, estimated u) removes nearly all of the H-side excess:
  regret at rho = 0 drops .00703 -> .00000, at rho = 1/4 .00875 -> .00341, at rho = 1/2 .00679 ->
  .00088. O2 (true u, estimated m1, m2) leaves E1 essentially intact (.957-.981 of E1 regret). The
  H-side cost is baseline-moment noise, not the reset budget; T49's refuted P5 is a moments problem.
- Boundary-consistent projection recovers part of the loss. At H rho = 0 E2 cuts regret 56%
  (.00703 -> .00306) and lifts P(release) .923 -> .967 (E0 1.000); at rho = 1/4 it cuts 11.5%
  (.00875 -> .00774); at rho = 1/2 it is neutral (+.00013). Clipping is one component; the feasible
  interior branch (q1 >= s) and baseline moment noise remain. K is unchanged (E1 = E2 = 0 release).
- At n = 2000 resets the K fix is free, so E2 is a small change that lowers the H-side price of the
  unknown-law decision by about a fifth on the three informative cells without touching K.

## E. Scope and non-claims
Synthetic; two-point worlds H and K only; dose-1 resets with n = 2000 only (n = 200 / 20000 not
re-run; T49 reported n = 2000 and 20000 nearly identical at H, supporting the u-is-not-the-cause
reading); native Ruby MT19937 stream, not numpy PCG64, so numbers are a fresh replicate; one
confirmatory run on the frozen seed; E2 rule frozen; O1/O2/O3 are oracle diagnostics, not feasible
estimators; no empirical data, no causal or collective-welfare claim; 2.11 OPEN, all HOLDs remain.

## F. Reproduction
```
ruby ruby/rithm211/r66_t50_study.rb                     # Rust kernel, 4.2 s
RITHM_KERNELS=0 ruby ruby/rithm211/r66_t50_study.rb    # pure-Ruby fallback, 43 s
ruby ruby/rithm211/test_r66_t50_projection.rb          # 8 tests, 46 assertions
ruby ruby/bin/rithm verify                             # 8/8 suites including T50
cd rust/rithm-kernels && cargo test --release --offline && cargo clippy --all-targets -- -D warnings
```
R66_T50_RESULTS.json sha256 7f96aa2357fe479f524694a4d04883892b7c2c5aec21eb6c90555ddf997b90ae
(kernel and pure-Ruby runs byte-identical); `bench_r66_t50_kernel.rb` 387.27 ms -> 20.16 ms on
`t50_cell_M2000_reps100` (19.21x, bit-exact parity, 3 repeats); Rust 15 tests passed, clippy clean.

## G. Next steps
1. Joint moment-weighted boundary fit matching (m1, m2, u) instead of dropping u on the boundary.
2. Oracle-(m1, m2) plus E2 jointly to separate the interior-branch noise from clipping.
3. Tighter intervals: M = 10000 with 3000 replicates and n in {2000, 20000} for the E2 contrast.
4. Independent empirical data and response drift remain the binding gates.

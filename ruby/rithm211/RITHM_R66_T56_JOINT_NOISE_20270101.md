# RITHM-2.11 R66-T56 — Joint (rho_hat, t5) Noise: Direct Measurement, Design-Level Pooled Boundary and Coupled-Gap Abstention

2027-01-01 KST. OPEN; synthetic theory, no participant data. Base `main` `56c1775`; prereg
`RITHM_R66_T56_JOINT_NOISE_PREREG_20270101.md` committed as `50be5cd` before the confirmatory
run. Parents T55 §G/§J, T54, T53, T52, T51, T50. Labels: FACT, COMPUTATIONAL, INFERENCE.

## A. Question and frozen frame (FACT)

T55 applied nine rho_hat-noise arms on the T53/T54 frame: K1 passed, K4 failed and after
K1-K5 no arm survived; T55 §G named the joint noise of (rho_hat, t5) or an external
design-level boundary as the next lever. T56 asks: (1) why K4 fails structurally on the
stored T55 numbers; (2) what the joint (rho_hat, t5) noise is, measured directly; (3)
whether a threshold-side design-level fix beats the {E3, E5} frontier: E12_lambda shrinks
the per-row anchor threshold t5 toward the cell-level pooled boundary t_pool (design-level
boundary, lambda in {0.25, 0.5, 0.75, 1.0}); E13_tau abstains to E3 inside the joint gap
band tau * s_gap (SD of t5 - rho_hat on the gate-open interior rows, tau in {0.25, 0.5, 1.0}).

Frozen: the T55 70-cell frame unchanged (seed 20261232; 60 T54 cells + ten n = 10000 probe
cells at M = 10000; worlds H/K, baseline 33/20, rho*_H = 0.3563377855762418). One
confirmatory run: 70 cells, 153 s (T51 kernel for n in {200, 2000, 20000}; pure-Ruby T50
simulator for the n = 10000 probe and rho = 1.0). `R66_T56_RESULTS.json` sha256
db24ad288937bc1770e07ff5569fbae734b200a1c4c01d1af3bbdc6edfe03741.

## B. Why K4 broke: structural recheck (FACT)

Every T55 arm is a monotone nondecreasing function of x = rho_hat within a cell (cell-constant
scaling c x for E10_js_*, additive shifts for E11_*, monotone positive-part EB for
E10_eb_emp), and release_from_law(L5, y) is nonincreasing in y; so each arm is the same
per-row comparison x < T_a(row) with a shifted threshold. The nine arms move one degree of
freedom, release propensity, and the arm regrets at rho = 1/4 and rho = 1/2 are anti-ranked
(H M = 10000, stored T55 JSON, average-rank Spearman):

| n | 1/4 vs 1/2 | 1/4 vs 3/8 |
|---:|---:|---:|
| 2000 | -0.937 | -0.992 |
| 10000 | -0.895 | -0.917 |
| 20000 | -0.852 | -0.958 |

(The prereg text quoted -0.917 / -0.883 / -0.800 from a quick pass; recomputed with
average ranks the values above hold, criterion <= -0.7 in all six.) At n = 2000 the six
arms with regret(1/4) <= E5(1/4) = .00286 have regret(1/2) .00415-.03244, all above E5
.00289; the only arms at or below E5(1/2) are E11_high_1 .00013 and E11_high_2 0, whose
regret(1/4) .00995 / .01980 exceeds the K3 bound .00215. K4 fails structurally inside the
T55 family: no monotone relocation of x passes K3 at 1/4 and the E5 bound at 1/2 at once.

## C. Joint (rho_hat, t5) noise, measured directly (COMPUTATIONAL)

H M = 10000 n = 2000, gate-open rows with finite x and t5 (d_g = 300 in every H cell;
t3 rows are the gate-open interior rows, 140-155):

| rho | sd_x | sd_t5 | corr_xt | gap_sd | var_ratio | corr_tu | corr_xm2 | corr_x3 | corr_t3m2 |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 | .0695 | .0577 | +.060 | .0876 | .941 | +.977 | +.069 | -.051 | +.327 |
| 1/8 | .0751 | .0577 | +.077 | .0912 | .926 | +.975 | -.067 | -.031 | +.311 |
| 1/4 | .0776 | .0581 | +.061 | .0941 | .941 | +.975 | -.228 | -.114 | +.310 |
| 3/8 | .0844 | .0583 | +.047 | .1003 | .956 | +.972 | -.354 | -.231 | +.241 |
| 1/2 | .0978 | .0587 | +.046 | .1117 | .959 | +.969 | -.410 | -.228 | +.180 |
| 3/4 | .1357 | .0598 | +.100 | .1427 | .926 | +.958 | -.449 | -.238 | -.036 |
| 9/10 | .1538 | .0618 | +.093 | .1604 | .936 | +.942 | -.502 | -.174 | -.139 |
| 1 | .1664 | .0669 | +.043 | .1766 | .970 | +.841 | -.294 | +.022 | -.490 |

Frontier cells at n = 10000 and n = 20000: sd_t5 .0299-.0312 at n = 10000 and .0226-.0236
at n = 20000; |corr_xt| .033-.089; var_ratio .944-.976 (n = 10000) and 1.014-1.026
(n = 20000); corr_tu .781-.897; corr_xm2 -.313..-.497; corr_x3 -.082..-.284;
corr_t3m2 -.022..+.157. s_gap (y-interior gap SD used by E13) is .083-.096 at n = 2000,
.069-.085 at n = 10000 and .074-.085 at n = 20000. K cells n >= 2000 have no crossing
(t5 nil, t5_rows = 0), so no joint diagnostic row is defined there.

**Reading (INFERENCE, from the table).** The T55 §G sentence ("rho_hat and m2 share the
same sample, so a high m2 lowers rho_hat and raises the threshold at once") does not hold
for the anchor threshold t5: corr(x, t5) is small and positive (.033-.089 at the frontier,
never near -0.3), and gap_var / (sd_x^2 + sd_t5^2) is .93-.98 (n = 2000, 10000) and
1.01-1.03 (n = 20000), i.e. the gap variance is the additive sum of the two variances.
t5 noise is dominated by the reset draw u (corr_tu .78-.98) and halves with n (.058 ->
.030 -> .023). The negative statistic-boundary correlation lives in the interior threshold
t3 instead: corr(x, t3) is negative in all nine frontier combinations (-.082 to -.284) and
tracks m2 (corr(x, m2) -.23..-.50; corr(t3, m2) +.08..+.33 at n = 2000 and 20000, about
zero at n = 10000). That asymmetry is why E3 and E5 differ: the interior threshold t3
moves against rho_hat (E3 has the better 1/4 cell), while the anchor threshold t5 does not.

## D. Pooled boundary, E12 and E13 arms (COMPUTATIONAL)

Pooled boundary calibration t_pool from the cell's gate-open means (mean m1, mean u):
H M = 10000 n = 2000 .3614-.3640; n = 10000 .3571-.3612; n = 20000 .3543-.3575; max
|t_pool - rho*_H| = .00761 over all 24 H M = 10000 cells; H M = 2000 cells status ok in
all 16 n >= 2000 cells; K n >= 2000 status 'no_crossing' (all 10), n = 200 status
'undefined' (all 20). t_pool is close to the oracle boundary E0 uses but is estimated only
from the cell's own rows.

H M = 10000 regret (frontier; wrong-row counts in brackets out of 300; miss / 300 =
9.2e-5 at 1/4, 1.6e-5 at 3/8, 1.26e-4 at 1/2):

| rho | n | E0 | E2 | E3 | E5 | E12_0.25 | E12_0.5 | E12_0.75 | E12_1.0 | E13_0.25 | E13_0.5 | E13_1.0 |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|

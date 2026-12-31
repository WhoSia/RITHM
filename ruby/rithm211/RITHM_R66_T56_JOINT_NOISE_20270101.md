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


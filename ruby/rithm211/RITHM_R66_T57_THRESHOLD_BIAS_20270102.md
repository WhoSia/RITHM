# RITHM-2.11 R66-T57 — Threshold Bias of the Interior Law at rho = 1/4, Pooled Three-Moment Boundary and Interior-Threshold Shrinkage

2027-01-02 KST. OPEN; synthetic theory, no participant data. Base `main` `4854575`; prereg
`RITHM_R66_T57_THRESHOLD_BIAS_PREREG_20270102.md` committed as `181a249` before the
confirmatory run. Parents T56 §F/§G/§K, T55, T54, T53, T52, T51, T50. Labels: FACT, COMPUTATIONAL, INFERENCE.

## A. Question and frozen frame (FACT)

T56 left the rho = 1/4 cell open: E3 beat the exact boundary E0 by 8 and 5 wrong rows at
n = 10000 and 20000 and its K3 killed every E12 arm; T56 §K named two remedies (shrink the
interior threshold t3 toward t_pool; a pooled (m1, m2, u) boundary). T57 asks why E3 wins at
1/4, whether the remedies beat the frontier, and whether the original K3 is a valid gate.
Frozen: the T56 70-cell frame unchanged (seed 20261232, 60 T54 cells + ten n = 10000 probe
cells at M = 10000, worlds H/K, baseline 33/20, rho*_H = 0.3563377855762418). One confirmatory
run: 70 cells, 226 s. `R66_T57_RESULTS.json` sha256
6daa69a0156b733affe115805da42ce8992792c825296a681003050839d9f86c. P0 identity: all 1890
inherited T56 field values (70 cells x 27 keys plus the H M = 10000 threshold field) equal
`R66_T56_RESULTS.json`, 0 mismatches.

## B. Threshold-level measurement: t3 is biased upward, t5 is not (COMPUTATIONAL)

H M = 10000, gate-open rows; t3 on interior rows, t5 on all open rows; b3 = mean(t3) - rho*_H,
b5 = mean(t5) - rho*_H (frontier cells):

| rho | n | b3 | sd_t3 | b5 | sd_t5 | frac t3 > rho* | frac t3 > t_pool | frac t5 > rho* |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1/4 | 2000 | +.0565 | .0660 | +.0036 | .0581 | .839 | .812 | .520 |
| 1/4 | 10000 | +.0613 | .0465 | +.0011 | .0299 | .924 | .924 | .503 |
| 1/4 | 20000 | +.0669 | .0508 | +.0013 | .0226 | .931 | .931 | .503 |
| 3/8 | 2000 | +.0530 | .0657 | +.0044 | .0583 | .806 | .794 | .530 |
| 3/8 | 10000 | +.0643 | .0498 | +.0012 | .0303 | .928 | .913 | .503 |
| 3/8 | 20000 | +.0655 | .0500 | +.0013 | .0231 | .953 | .953 | .490 |
| 1/2 | 2000 | +.0589 | .0618 | +.0041 | .0587 | .849 | .829 | .540 |
| 1/2 | 10000 | +.0641 | .0521 | +.0022 | .0312 | .912 | .898 | .510 |
| 1/2 | 20000 | +.0705 | .0530 | +.0009 | .0236 | .919 | .919 | .523 |

Across the 24 H M = 10000 cells with n >= 2000: b3 is +.0515 to +.1192 (always positive),
|b5| <= .0086, |b3| > |b5| in all 24, t3_rows 138-170. The anchor threshold t5 is unbiased and
its SD halves with n; the interior-law threshold t3 sits .05-.07 above the oracle boundary
in 81-95% of rows at every frontier n and does not converge to rho*_H. The E3 law is the
two-point fit from the row's own (m1, m2, u), whose boundary q1 = s is active in world H
(q1 > s on the interior branch), so its threshold is a level-biased functional, not new
information about rho.

## C. Why E3 beats E0 at rho = 1/4: the bias flips rows (COMPUTATIONAL)

H M = 10000 rho = 1/4, e0 = (x < rho*_H), d3 = E3 decision; A = E0 wrong and E3 right,
B = E0 right and E3 wrong:

| n | E0 wrong | E3 wrong | A | B | A - B | A interior | B interior |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 2000 | 22 | 22 | 9 | 9 | 0 | 2 | 5 |
| 10000 | 39 | 31 | 12 | 4 | 8 | 5 | 0 |
| 20000 | 33 | 28 | 8 | 3 | 5 | 5 | 0 |

A - B equals e0_wrong - e3_wrong in every cell (identity). At n = 10000/20000 E3's whole
1/4 advantage is rows with rho*_H <= x < t3 (x above the oracle boundary, below the biased
threshold): 12-4 and 8-3; at n = 2000 the bias cancels (9-9). At 3/8 and 1/2 the same bias
flips the other way: n = 10000, 3/8 A 7 / B 42, 1/2 A 0 / B 38. The E3 win at 1/4 is bought
by the same upward bias that costs it at 3/8 and 1/2.

## D. K3 audit on the stored T56 JSON (FACT, no new simulation)

At H M = 10000 rho = 1/4 the original K3 bound E3 + 0.15 (E5 - E3) is .002151 / .002924 /
.002620 at n = 2000 / 10000 / 20000. E0's own regret is .002026 / .003592 / .003039: the
oracle boundary rule applied to the same noisy rho_hat fails the original K3 at n = 10000
and n = 20000 (E0 lies above the bound in 2 of 3 n). Referencing the same 15% gap to E0
instead (K3' bound = E0 + 0.15 max(0, E5 - E0) = .002151 / .003592 / .003039) and reading
K1, K2, the 1/2 condition and K5 from the same JSON: the T56 arms surviving K1-K5 are
exactly **E12_0.75 and E12_1.0** (E12_0.25 / E12_0.5 fail K3' at n = 2000; E13 arms fail the
1/2 condition). Recorded as a recalibrated re-reading of the stored numbers; the recorded
T56 verdict MIXED stands.

## E. Pooled three-moment boundary t_pool3 (COMPUTATIONAL)

invert_boundary of the gate-open means (m1, m2, u): status ok in 24/24 H M = 10000 cells
with n >= 2000; but |t_pool3 - rho*_H| is .0008-.0137 (mean .0064) against .0002-.0076
(mean .0030) for the two-moment t_pool; it exceeds .01 in 4 of 24 cells (max .0137 at
rho = 1, n = 2000), and it is closer than t_pool in only 4 of 24. At n = 20000 t_pool3 is
still +.008 high (q1 > s from the fitted moments) while t_pool is within .001: the extra
m2 moment carries panel-level noise that does not shrink with the reset budget n. K cells
n >= 2000: no_crossing 10/10; n = 200 cells: undefined 20/20.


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

## F. T57 arms, gates and verdict (COMPUTATIONAL)

Frontier H M = 10000 regret (E0 .00203/.00359/.00304; E3 .00203/.00286/.00258; E5
.00286/.00332/.00286 at 1/4 n = 2000/10000/20000):

| rho | n | E0 | E3 | E5 | E12_0.75 | E12_1.0 | E14_0.25 | E14_0.5 | E14_0.75 | E14_1.0 | E15 |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1/4 | 2000 | .00203 | .00203 | .00286 | .00203 | .00203 | .00184 | .00175 | .00166 | .00175 | .00203 |
| 1/4 | 10000 | .00359 | .00286 | .00332 | .00350 | .00359 | .00286 | .00304 | .00322 | .00332 | .00368 |
| 1/4 | 20000 | .00304 | .00258 | .00286 | .00304 | .00295 | .00258 | .00267 | .00276 | .00304 | .00249 |
| 3/8 | 2000 | .00216 | .00276 | .00237 | .00226 | .00224 | .00276 | .00265 | .00258 | .00242 | .00232 |
| 3/8 | 10000 | .00200 | .00257 | .00203 | .00206 | .00201 | .00247 | .00244 | .00232 | .00205 | .00195 |
| 3/8 | 20000 | .00208 | .00265 | .00210 | .00208 | .00210 | .00258 | .00252 | .00227 | .00211 | .00223 |
| 1/2 | 2000 | .00113 | .00767 | .00289 | .00113 | .00138 | .00654 | .00465 | .00314 | .00214 | .00151 |
| 1/2 | 10000 | .00163 | .00641 | .00239 | .00176 | .00163 | .00515 | .00440 | .00327 | .00201 | .00163 |
| 1/2 | 20000 | .00239 | .00880 | .00327 | .00264 | .00239 | .00754 | .00603 | .00427 | .00251 | .00314 |

Frontier mean (9 cells): E0 .00223, E12_1.0 .00226, E15 .00233, E14_1.0 .00237, E5 .00267,
E14_0.75 .00283, E14_0.5 .00335, E14_0.25 .00381, E3 .00426. All five arms pass K1 (n = 200
equals E2) and K2 (K cells zero). E14 moves monotonically from E3 to the pooled boundary
as lambda rises and restores the 1/2 ordering (E14_1.0 .00201/.00251 vs E5 .00239/.00327 at
n = 10000/20000) at the cost of the 1/4 bias gain. E14_1.0 fails the recalibrated gate at
K5 only (3/8 n = 2000 .00242 > max(E2 .00218, E5 .00237) = .00237); E15 fails K3' at 1/4
n = 10000 only (.00368 > .00359, one wrong row, 40 vs 39); E14_0.25 / 0.5 / 0.75 fail the
1/2 condition. Under the original K3 every T57 arm is killed: E14_0.25 passes K3 at all
three n but fails the 1/2 condition and K5; E14_0.5, E14_0.75, E14_1.0 and E15 fail K3 at
1/4 n = 10000 (E15 passes n = 20000). **No T57 arm survives the
recalibrated gate and none beats E12_1.0's frontier mean: verdict NEGATIVE** (the T56 §K
remedies do not beat the frontier; the repair is the K3 recalibration of §D, not a new arm).

## G. Pre-registered predictions (verdicts)

- P0 PASS. 1890 inherited T56 fields equal, 0 mismatches.
- P1 PASS. b3 > 0 in all 24 cells with t3_rows >= 50 (t3_rows 138-170); b3 .0530-.0705 in
  the 9 frontier cells (inside [.02, .12]); |b5| <= .010 in all 24 (max .0086); |b3| > |b5| 24/24.
- P2 PASS. frac t3 > rho* .806-.953 (>= .70 in 9/9); frac t3 > t_pool .794-.953 (9/9);
  frac t5 > rho* .490-.540 (inside [.35, .65], 9/9).
- P3 PASS. n = 10000: A 12, B 4, A - B 8; n = 20000: A 8, B 3, A - B 5; both equal the
  stored E0 - E3 wrong-row excess (39 - 31, 33 - 28) with A > B.
- P4 PARTIALLY REFUTED. (a) status ok 24/24 but |t_pool3 - rho*_H| <= .01 fails in 4 of 24
  (max .0137); (b) mean |t_pool3 - rho*_H| .0064 > mean |t_pool - rho*_H| .0030 REFUTED
  (closer in 4 of 24); (c) PASS (K no_crossing 10/10, n = 200 undefined 20/20).
- P5 PARTIALLY REFUTED. 11 of 12 subclaims hold: 1/2 E14_1.0 <= E5 (.00201 <= .00239,
  .00251 <= .00327) and E15 <= E5 (.00163 <= .00239, .00314 <= .00327); 3/8 E14_1.0 <= E3
  (.00205 <= .00257, .00211 <= .00265) and E15 <= E3 (.00195 <= .00257, .00223 <= .00265);
  1/4 E14_1.0 >= E3 (.00332 >= .00286, .00304 >= .00258); fails E15 >= E3 at 1/4 n = 20000
  (E15 .00249 < E3 .00258).
- P6 PASS. Original K3 bound .002924 / .002620 below E0 .003592 / .003039 at n = 10000 /
  20000; e0_passes_original_k3 false; survivors under K3' exactly E12_0.75 and E12_1.0.
- P7 PARTIALLY REFUTED. No T57 arm survives under the original K3 (holds) and the
  recalibrated-gate verdict is NEGATIVE (holds); but the prediction that E14_0.75 fails
  K3' at n = 2000 is REFUTED (it passes K3' at all three n; it fails the 1/2 condition and
  K5), and among E14_1.0 / E15 only E15 fails K3' (E14_1.0 fails K5 instead).

## H. Reading (INFERENCE)

- E3's rho = 1/4 advantage is a threshold level bias (+.05-.07) of the interior-law fit,
  present at every rho and every n, not information about rho; it is why E3 is also the
  worst arm at 1/2. Any unbiased boundary rule, E0 included, is above the original K3 bound
  at 1/4 n = 10000/20000, so the original gate rejects the oracle rule itself.
- Recalibrating K3 to the oracle boundary E0 (K3') lets the T56 pooled-boundary arms
  E12_0.75 and E12_1.0 pass K1-K5 on the stored JSON; that is the repair T56 §K needed.
- Shrinking the interior threshold toward t_pool (E14) removes the bias and recovers the
  3/8 and 1/2 ordering, ending at the pooled boundary (E14_1.0 within one half row of K5);
  the pooled three-moment boundary (E15) is less calibrated than the two-moment t_pool
  because the m2 moment adds panel noise that does not shrink with n.
- Scope: synthetic single seed, 70-cell frame, design-level pooled boundaries; no
  empirical, causal or welfare claim.

## I. Verification

- `ruby ruby/rithm211/test_r66_t57_threshold_bias.rb`: 6 runs, 2872 assertions, 0 failures
  (see `TEST_RECEIPT_T57.txt`).
- `ruby ruby/bin/rithm verify`: 16/16 suites PASS (T42, T43, T44, T46/T49 exact, T48, T50-T57, SSM x3).
- Python +0 B (no `.py` file touched); Rust crate untouched (0 lines); no workflow file touched.

## J. Reproduction

```
ruby ruby/rithm211/r66_t57_study.rb                  # 70 cells, 226 s
ruby ruby/rithm211/test_r66_t57_threshold_bias.rb    # 6 tests
ruby ruby/bin/rithm verify                           # 16/16 suites
```

R66_T57_RESULTS.json sha256 6daa69a0156b733affe115805da42ce8992792c825296a681003050839d9f86c.

## K. Next steps

1. E14_1.0 and E15 each miss the recalibrated gate by one boundary only (K5 3/8 n = 2000
   by .00005; K3' 1/4 n = 10000 by one wrong row): a pooled-boundary arm that also trims
   the 3/8 n = 2000 cell (e.g. t_pool + (1 - lambda) t5 blend) is the nearest open lever.
2. The t3 bias (+.05-.07) is a property of the boundary world H (q1 = s): a world with q1
   strictly above s would tell whether the bias is boundary-specific; that is a new world
   and needs its own stated question.
3. E12 presumes exchangeable replicate rows; a single-sample version pooling over
   agents/groups inside one row remains open.

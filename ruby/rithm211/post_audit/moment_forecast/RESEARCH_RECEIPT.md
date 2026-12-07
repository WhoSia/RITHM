# RITHM — Mean-Preserving Dispersion Forecast (2026-12-07)

Base main 7d0b01abcb511abb9d38d8bac3e3d3ec665e09e8. RITHM-2.11 OPEN. Same authorized restricted Noussair–Qiao source, SHA256 e6adce2da4d1c01455e912aa15144f192108394cbec0bd7f767e2732dcec9953; 24 sessions/5,472 round-3–40 targets. Reuse pinned sibling forecast.py loader and alpha=20 history-matched product. No raw data redistributed. All target outcomes from outer training sessions only used for fitting; test context keys only used to evaluate probabilities. The baseline and tilt use the same observer inputs. Prior phase cutoff and source explored before, not a new prospective cohort.

q(s) proportional to p(s) exp(theta*(s-mu)^2+beta*(s-mu)), mu=E_p S, beta obtained by bisection to maintain E_q S=mu. Positive support on 0..6. Fit one global theta or two phase-specific theta on outer-training conditional log likelihood, fixed bound [-1,1], no held-out tuning. Original baseline probabilities estimated from the same outer-training rows (not inner cross-fitted); not a claim of unbiased training likelihood. Conditional mean preserved, not both directional means. By differentiation under the mean constraint, d E_q[(S-mu)^2]/dtheta = Var_q((S-mu)^2)-Cov_q((S-mu)^2,S)^2/Var_q(S) >= 0 by Cauchy–Schwarz, strictly positive for full support. Cost difference = .5 variance difference under matched occupancy mean, not proof of particular behavioral dependence. Compare a scalar phase residual correction directly on expected cost as cost-only rival; clipping to feasible cost range; no distribution metrics for cost-only predictor.

## Observed results (equal-session means)

| model | logloss | cost MSE | cost MAE | signed cost bias |
|---|---:|---:|---:|---:|
| history_product |1.405784048|.517439436|.462461469|+.045467406|
| history_joint |1.426768824|.518539365|.442107223|-.004968145|
| phase_count |1.417886296|.523556171|.436088846|+.006224619|
| global_tilt |1.405021169|.515533833|.431919677|-.010114646|
| phase_tilt |1.404436589|.515177210|.433285434|-.010094504|
| cost_only_phase_residual |N/A|.515371801|.437005802|-.008053951|

Global theta mean -.05687138; early -.02417323, late -.06737330. All fitted theta negative. Maximum occupancy mean error 2.958e-13. Global tilt cost MAE delta -.03054179 vs history product, 24/24 sessions better, fixed OOF session bootstrap 95% interval [-.03200636,-.02887120]; logloss delta -.00076288 [-.00448080,.00334791], cost MSE delta -.00190560 [-.00573888,.00249527]. Phase tilt logloss delta -.00134746 [-.00481002,.00247866], MSE delta -.00226223 [-.00584541,.00167812]. No statistical superiority claim for logloss/MSE, no causal inference, no field benefit or withdrawal identification. Fixed OOF bootstrap, shared training folds and exploratory multiplicity remain. Low-dimensional distribution is a useful cost-MAE candidate; simple cost-only residual remains serious competitor. Negative theta means conditional underdispersion relative to baseline, not proof of negative interaction. No new literature admission or independent replication.

Replay from repository layout: python -m unittest -v test_moment_forecast.py; python moment_forecast.py /path/to/authorized.zip > replay.json; compare results.json. 4 tests pass including 100 random laws, exact zero tilt, monotonic variance, parameter recovery, invalid inputs and overlap rejection. JSON byte-identical on second run. Single run measured 4.94s. Existing NumPy/pandas/SciPy; no optimization warranted. No remote CI claimed. No change to prior forecast.

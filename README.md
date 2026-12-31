# RITHM — Route-choice Inertia and Traffic Hysteresis Modeling

## Latest 2.11 research handoff — T56 (2027-01-01)

**RITHM-2.11 R66-T56**: [joint (rho_hat, t5) noise: direct measurement, design-level pooled boundary and coupled-gap abstention](ruby/rithm211/RITHM_R66_T56_JOINT_NOISE_20270101.md) · [preregistration](ruby/rithm211/RITHM_R66_T56_JOINT_NOISE_PREREG_20270101.md) · [results JSON](ruby/rithm211/R66_T56_RESULTS.json). Parent [T55](ruby/rithm211/RITHM_R66_T55_RHO_NOISE_20261231.md) and T54-T50 results stand. Synthetic only, no participant data. T56 first shows why T55 K4 failed structurally: every T55 arm is a monotone transform of rho_hat (one threshold-shift degree of freedom) and on the stored T55 JSON the nine arms' regrets at rho = 1/4 and rho = 1/2 are anti-ranked (Spearman -0.85 to -0.99). Direct measurement on the gate-open rows of the same T55 70-cell frame (seed 20261232; all 1712 inherited T55 field values reproduce R66_T55_RESULTS.json): the anchor threshold noise is additive and nearly independent of rho_hat (corr(x, t5) .03-.09; SD(t5) .058 -> .030 -> .023 at n = 2000/10000/20000, driven by the reset draw u, corr .78-.98; gap variance = sd_x^2 + sd_t5^2 within 2-7%), while the negative statistic-boundary correlation lives in the interior threshold t3 instead (corr(x, t3) -0.08..-0.28 through m2). Design-level fix E12_lambda shrinks t5 toward the cell-level pooled boundary t_pool (mean m1, mean u over gate-open rows): t_pool is within .0076 of rho*_H and E12_1.0 equals the oracle boundary E0 in 19 of 24 H M = 10000 cells; it lowers the nine-comparison frontier mean to .00226 vs E5 .00267 and E3 .00426, wins rho = 1/2 by 1.4-2.1x vs E5 (wrong rows 11 vs 23 at n = 2000, 13 vs 19 at n = 10000, 19 vs 26 at n = 20000) and ties or wins 3/8, but at rho = 1/4 it is 3-8 wrong rows behind E3 at n = 10000/20000 (even E0 is 4-8 rows behind there), so K3 kills every E12 arm at n = 10000/20000, K4 fails again and the verdict is MIXED; E13 coupled-gap abstention is NEGATIVE (the same E3-E5 trade-off). P0-P1, P3-P6, P8 PASS; P2(e) PARTIALLY REFUTED. n = 200 defence and K negative control hold. Tests: `ruby ruby/rithm211/test_r66_t56_joint_noise.rb` (7 tests, 2404 assertions); `ruby ruby/bin/rithm verify` (15/15 suites including T56); study 153 s, R66_T56_RESULTS.json sha256 db24ad28...; Python +0 B. Part B: 1:1 Ruby port of ashraf_moments `verify_feasibility.py` with byte-identical stdout (sha256 0e751637...; Ruby 83.1 ms vs Python 32.4 ms in-process).

## Current research generation — RITHM-2.11 OPEN (2026-12-01)

**Decision-Relevant Behavioral Measurement under Dynamic Partial Identification.** [2.11 charter](ruby/rithm211/RESEARCH_CHARTER.md) · [T39 bridge](ruby/rithm210/RITHM_R66_T39_LATENT_TRANSPORT_20261201.md) · [priority ledger](ruby/rithm210/R66_T39_PRIORITY_LEDGER.csv). Organizational successor to 2.10; unfinished scientific gates remain HOLD. General recurrent state-gate transport: stationary cost change under full release is Cov_pi(q,c)/E_pi(q), classical reweighting applied to observationally equivalent latent revision. Exact non-reset shared-scalar reversal, plus partial-release dose sign crossing at 9/19. Matched same-source 24-session gross versus net observation reduces model-conditional stationary cost width 1.003404→.536560; all 1000 paired session bootstrap reductions positive. Not observed causal effects, independent replication, or validated latent gate. Zhou et al. 2019/2020 directly precede reconsideration/actual switching distinction; no novelty clearance. Local recovered T33/T35/T36/T38/T39 23/7680 passed, not T37 or all-history replay. T40 starts 2.11: shared individual opportunities, policy-family measurement and response drift, independent validation. Same main, no forced migration or bot commits.

## Active reproducible Ruby/Go workflow

Run from repository root:

```sh
bash scripts/rithm28-ruby-go-check.sh
ruby ruby/rithm28/p1p12/test.rb
bash scripts/rithm28-p1p11-typed-evidence.sh
bash scripts/rithm28-p1p11-linked-evidence.sh
ruby ruby/rithm28/p1p18/test_composition_court.rb
ruby ruby/rithm28/p1p18/test_prefix_bound.rb
bash scripts/rithm28-p1p18-dual-revocation.sh
```

See [Ruby–Go gate workflow](.github/workflows/rithm-ruby-go.yml) for CI invocation and pinned runtime versions. The legacy Python/R gate [rithm20-ci.yml](.github/workflows/rithm20-ci.yml) still runs historical source/fixture checks; **do not remove its dependencies without replacing its reproducibility coverage**. Earlier work under `src/`, `tools/`, `tests/`, `R/`, `cpp/`, `rust/`, `js/`, `ruby/` and `go/` is not necessarily obsolete merely because it is outside today's Ruby/Go mainline.

## Ruby mainline and native kernels (2026-12-31)

The primary workflow entry point is `ruby ruby/bin/rithm verify` (Ruby 2.11 exact suites, including native-Ruby T48 exact laws and SSM kernel parity checks). `rust/rithm-kernels/` (std-only cdylib) accelerates the Python P23 receipt court and the Ruby-2.10 SSM generative simulation; the original Python and Ruby paths remain the fallback (`RITHM_KERNELS=0`). See [AGENTS.md](AGENTS.md) and [rust/rithm-kernels/README.md](rust/rithm-kernels/README.md).

## Historical preservation and navigation

**Full README snapshot before 2026-10-18 retirement**, including every historical P1-P1–P1-P12 and 2.6/2.7/P0 stage description: [Drive archival document](https://docs.google.com/document/d/19-g8WThlmE51Kg6ys11Fym50nItQtBiALDRNxamqk98/edit). Verified byte-for-byte text against the GitHub README blob `93448cfe0e30229d6f9876c53559a8d5d5724995`. The archived prose reflects its **as-of-stage** status; it does not override this current header.

**Five retired P28 specialist checks** (C++ exact long-run reconstruction, unexecuted Rust variant, Ruby crosscheck + person-history audits, and R session audit) are retained verbatim with each original blob SHA in [Drive code archive](https://docs.google.com/document/d/1_9rW5-XEOLtzeM7SXzC97O952Frqsi2ARGd-aQJmLfo/edit). See the [Drive retirement manifest](https://docs.google.com/document/d/16fSQrjVIEh9StUmmvqw88uja1aTri7qI7JTETTiTnYE/edit) for the five original paths, blob SHAs and exact deletion commits. These files are historical independent checks, not part of the 2.8 Ruby/Go CI mainline. To reconstruct those historical experiments, consult the Drive copies and [P28 replay protocol](docs/rithm27_p28_replay.md); do not silently claim an archived historical command still works from a fresh current checkout.

- [Research transition ledger](docs/rithm27_flowing_transition_20261013.md), [P29 finite-memory automata](docs/rithm27_p29_finite_memory_congestion_automata_20261013.md), [P27 original-source bounds](docs/rithm27_p27_source_conditional_welfare_bounds_20261013.md).
- [2.6 source and observation studies](docs/REPRODUCIBILITY.md), [2017 derivative data provenance](data/README_RITHM23_2017.md), [original P23/P24 bridging](docs/rithm23_origin_to_welfare_bridge.md).
- [Historical RITHM-2.0–2.7 README record](docs/PROJECT_HISTORY_20261012.md) and original repository history also preserve prior findings; neither is a license to reassert superseded stage labels.

## No-promotion and contribution guard

- **P2:** requires more than syntactic identifier mismatch; seek distinct composition failures involving contemporaneously valid independently authorized evidence and person-indexed outcomes.
- **2.9:** requires an independently checkable general theoretical result, rigorous overlap/novelty review and explicit source/field-validity boundaries; a large collection of successful synthetic tests is insufficient.
- **No new human recruitment or experiments.** Keep the original authorized observational datasets distinct from synthetic clocks and witnesses.
- CI automation is welcome for tests, but **no `github-actions[bot]` commit author/committer**. Check authored/committed identities after changes.
- **Drive is preservation; GitHub is runnable code; Notion is the judgment ledger.** Do not delete an active dependency because an implementation language has changed.

## Map

[`R/`](R) · [`cpp/`](cpp) · [`data/`](data) · [`docs/`](docs) · [`go/`](go) · [`js/`](js) · [`ruby/`](ruby) · [`rust/`](rust) · [`scripts/`](scripts) · [`src/`](src) · [`tests/`](tests) · [`tools/`](tools)

## Start here

[AGENTS.md](AGENTS.md) · [CLAUDE.md](CLAUDE.md)

## Earlier README

The full chronology that used to be on this page is unchanged in [README at a2c3f494](https://github.com/WhoSia/RITHM/blob/a2c3f494e630c157013e9bbbf9ec5487a251a778/README.md). "Current" labels there describe their own dates.

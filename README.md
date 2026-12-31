# RITHM — Route-choice Inertia and Traffic Hysteresis Modeling

## Latest 2.11 research handoff — T51 (2026-12-31)

**RITHM-2.11 R66-T51**: [reset-budget sweep for the combined fiber estimator: baseline-moment vs reset-budget noise and the E2 boundary-consistent projection](ruby/rithm211/RITHM_R66_T51_RESET_BUDGET_20261231.md) · [preregistration](ruby/rithm211/RITHM_R66_T51_RESET_BUDGET_PREREG_20261231.md) · [results JSON](ruby/rithm211/R66_T51_RESULTS.json). Parent [T50](ruby/rithm211/RITHM_R66_T50_BOUNDARY_PROJECTION_20261231.md) oracle decomposition and T49/T48/T47/T46/T45 results stand. Synthetic only, no participant data. T50 fixed the dose-1 reset budget at n=2000 and left n in {200, 20000} untested. T51 sweeps n in {200, 2000, 20000} over T50's 12 cells with E0/E1/E2/O1/O2/O3 unchanged (36 cells, seed 20261232, fresh native Ruby MT19937 stream per cell). All P1-P7 pass: the 12 n=2000 cells reproduce R66_T50_RESULTS.json exactly; at K (M=10000, rho=0) the wrong release is pure reset-budget noise (.117 at n=200 -> .000 at n=2000 and 20000; O1 .120, O2 0 at n=200), while the H-side floor is baseline-moment noise at every n (E1 .00917/.00703/.00519 at rho=0; O2 >= O1 at rho 0, 1/4 for every n; n=200 -> 20000 cuts mean E1 regret only 13%); E2 boundary projection stays weakly dominant at every n (H rho=0 .00917 -> .00733, .00703 -> .00306, .00519 -> .00336; all 36 cells E2 <= E1 + .002) and equals E1 at K. Diagnostics: baseline boundary-threshold SD sigma_B 0.21-0.26 at M=10000 and 0.47-0.57 at M=2000; empirical crossover n_cross = c_w/sigma_B^2 = 237-395 (M=10000) and 48-78 (M=2000); analytic gap crossover n* 58.8 (H rho=0), 228.1 (H rho=1/4), 172.2 (K rho=0). Native Ruby plus Rust T51 kernel over t50.rs (22.72x at n=20000, bit-exact parity, pure-Ruby fallback identical on all 36 cells). Tests: `ruby ruby/rithm211/test_r66_t51_sweep.rb` (6 tests, 295 assertions); `ruby ruby/bin/rithm verify` (9/9 suites including T51); R66_T51_RESULTS.json sha256 2e20c110...; no workflow path covers `ruby/rithm211` (rithm20-ci runs root tests only).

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

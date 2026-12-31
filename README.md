# RITHM — Route-choice Inertia and Traffic Hysteresis Modeling

## Latest 2.11 research handoff — T52 (2026-12-31)

**RITHM-2.11 R66-T52**: [reset-anchored boundary fit for the combined fiber estimator: using the reset moment on the projected branch](ruby/rithm211/RITHM_R66_T52_ANCHORED_BOUNDARY_20261231.md) · [preregistration](ruby/rithm211/RITHM_R66_T52_ANCHORED_BOUNDARY_PREREG_20261231.md) · [results JSON](ruby/rithm211/R66_T52_RESULTS.json). Parent [T51](ruby/rithm211/RITHM_R66_T51_RESET_BUDGET_20261231.md) reset-budget sweep and T50/T49/T48/T47/T46/T45 results stand. Synthetic only, no participant data. T51 showed the H-side floor is baseline-moment noise and that E2's boundary projection drops the reset moment u on the projected branch (q1 < s). T52 anchors that boundary law on u instead: E3 fits (m1, u), E4 fits (m2, u). On the unchanged T51 36 cells (seed 20261232; every E0/E1/E2/O1/O2 and diag field reproduces R66_T51_RESULTS.json exactly) all prereg P1-P7 pass: E2's boundary branch is selection-biased (implied release threshold rho* mean .230-.246 at H M=10000 n=20000 vs exact .3563) while E3 recovers .357-.358 (SD .022) and removes 46-52% law-only boundary errors at rho=1/4; mean H M=10000 regret over rho 0,1/4,1/2 falls from .00590 to .00323 (n=2000) and .00650 to .00379 (n=20000), rho=0 errors vanish (E3 0 = O1), at M=2000 .01522 -> .00784 and .01573 -> .00758; trade-off at rho=1/2 (+.0005 to +.0016) and the n=200 negative control loses as predicted (.00515 -> .01018 at M=10000 rho=1/2); K stays at 0 release for n>=2000; 54-65 of the remaining rho=1/2 errors sit in the non-projection interior branch. Native Ruby plus the unchanged T51 Rust kernel `rithm_t51_cell` (study 28 s vs 182 s pure-Ruby fallback, byte-identical R66_T52_RESULTS.json sha256 ec3f94da...; cell bench 24.85x exact; no new kernel export was needed because T52 changes only the estimator layer). Tests: `ruby ruby/rithm211/test_r66_t52_anchor.rb` (7 tests, 878 assertions); `ruby ruby/bin/rithm verify` (10/10 suites including T52); no workflow path covers `ruby/rithm211` (rithm20-ci runs root tests only).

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

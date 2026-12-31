# RITHM agent rules

## Founding question and anti-drift (owner direction, 2026-10-09)
RITHM studies behavioral inertia, repeated route choice, congestion dynamics and collective welfare: how path dependence becomes economic inefficiency (origin: energy transition path dependence, 2026-07-28).
Drift is the main failure mode. When a step turns a question about choice, inertia or welfare into "internal observation missingness", sensor plumbing or another proxy problem, stop and record the drift before continuing. The owner's ambiguity is the source of the creativity: do not silently replace it with a technical proxy.

## Claim boundaries
- Never turn an improvement in individual prediction into a claim about collective welfare (owner, 2026-10-10). State the level that was measured.
- Do not add a fifth city to wander in once preseal is done (owner, 2026-09-11); a new city needs a new stated question.
- Keep positive and negative results together; never erase the side that is inconvenient (2026-10-10 handoff rule).
- Version names are plain numeric `RITHM-2.x` only; no Generation or dated-stage names (owner, 2026-10-09).

## Working rules
- Recover state first: the Notion entry, the Drive chat archive (`RITHM n.md`) and `main` HEAD; the README is a summary.
- Commit small verified units frequently as `WhoSia <71053804+WhoSia@users.noreply.github.com>`; no AI attribution trailer; GitHub Actions and bots never author commits; `main` only.
- Evidence labels: FACT / INFERENCE / UNVERIFIED. Never fill in a missing date, number or source.
- Literature: read papers directly (owner, 2026-07-29); every cited work not held in `RESEARCH_OS_LITERATURE` goes to the single Google Doc `00_MISSING_LITERATURE` (re-read, append, read back); extend an existing study note before writing a new one.
- Writing: no AI-flat patterns (the "단순한 A가 아니라 B" contrast, symmetric three-item lists, stacked caveats that say nothing). Say what was measured, what failed, and what comes next.
- Cleanup: "깨끗한 사람은 남기고 간 자리도 깨끗하다" — scratch downloads, scratch runs and superseded experiment folders go to Drive/Notion with a pointer or are removed once the receipt is saved.

## Code defaults (owner direction, 2026-12-25)
- Lazy-senior reuse first: prefer existing repo code, the standard library and an already-installed dependency before writing a new helper, wrapper or abstraction. Delete unused helpers instead of keeping them "for later". No speculative frameworks or config layers.
- Keep it safe: boundary validation, error handling, security boundaries and small tests stay mandatory; "lazy" never means skipping checks.
- Native speed only where measured: rewrite a path in Rust (or another native language) only when profiling shows it is the hot path, and record the measured before/after numbers in the receipt. No full rewrite by language taste.
- Native kernel: `rust/rithm-kernels/` (std-only cdylib) accelerates the P23 receipt court `asof` through `tools/traffic_sources/rithm_kernels.py` and the Ruby-2.10 SSM generative/activity hot loop (`ruby/rithm210/p3/ssm_kernels.rb`, measured 16-17x); `RITHM_KERNELS=0` keeps the original Python/Ruby paths; build with `cargo build --release --offline`; numbers come from `tools/traffic_sources/bench_rithm_kernels.py` and `ruby/rithm210/p3/bench_ssm_kernels.rb`. Ruby mainline entry point: `ruby ruby/bin/rithm verify`.

## Scope and upkeep (owner, 2026-12-25)

- After each commit run `git log -1 --format='%an <%ae> | %cn <%ce>%n%B'` and check identity and trailers. Fetch before pushing, push fast-forward only, and never rewrite history without the owner's approval.
- `README.md` holds the current state only. Replace the status text instead of stacking dated entries on top; history lives in Git, Drive and Notion.
- Extend an existing experiment or document before adding one. Actively work at most three lines at once; park one with a one-line reason before opening another.
- Before a run meant to confirm something, commit the question, the method and the result that would refute it. Report failed and negative runs next to successful ones.
- Handing work to another model: in the lab's Notion page, newest at the bottom, write sender, receiver, time, base commit and numbered requests. Re-read the page and fetch before saying what the other side did or did not do.

## Knowledge inbox

Shared research inbox procedure moved verbatim to [docs/agents/knowledge-inbox.md](docs/agents/knowledge-inbox.md) — read it before substantive research.

## Anti-Drift & Lean Context (H33)
- Pin at start (immutable across compactions): write 3–5 lines once — `GOAL` (exact user outcome), `KEEP/BAN` (hard constraints & exact IDs/terms), `VERIFY` (done criteria) — never paraphrase from summary memory; re-read the pinned block after any compaction/long gap.
- Log short, pointer-first: ≤1 line per step (`fact + ID/path/commit/hash + delta`); no prose recaps, pasted outputs, or stacked history (details live in Git/Drive/receipt).
- Read lean, preserve essence: load JSON/TOC/targeted diffs before full files; never trim hard constraints, exact numbers, or user prohibitions to save tokens.

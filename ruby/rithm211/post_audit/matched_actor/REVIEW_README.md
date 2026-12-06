# RITHM T45 — matched actor-observation budget review (2026-12-03)

Fixed synthetic two-actor model, dose d=1, 21 actions, same finite oracle. The original T45 joint n=20 certificate is [0.019657211,0.023841998]. The new marginal n=40 certificate is [0.024339809,0.026784293]. Both observe 40 actor-decisions; independent environment counts differ, so this is not a cost-matched or human-subject comparison. Certified relative improvement >= 2.045% (rounded down); grid evaluation approximately 19.324%, not a global certificate. Original equal-snapshot comparison remains valid in its narrower scope. Additive normalized costs: total premium < 0.000497811 preserves the conservative strict advantage; per joint episode premium over twice a marginal episode < 0.00002489055.

Run `python replay_matched_40.py` with Python 3, NumPy and SciPy. It replays the fixed policy and prior from matched_actor_40.json using the original T45 functions and asserts the integer endpoints and numerical grid value. This replay passed on the current runtime. The interval proof inherits T45's IEEE-754 and analytic mesh assumptions. The original joint certificate is included as a reference, not newly re-run by this replay. No GitHub commit, no raw human data, no new human experiment.

Notion decision record: https://app.notion.com/p/42bef561cf928175b95bc6f6f77572e5

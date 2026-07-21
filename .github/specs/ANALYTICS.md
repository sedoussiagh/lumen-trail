# Analytics specification

## Principles

- The MVP works without analytics or a network connection.
- Collect the minimum event data needed to answer a documented product question.
- Never collect names, email, advertising identifiers, precise location, contacts, free-form text, tokens, or persistent raw device identifiers.
- Keep offline event queues bounded and discard old events safely.

## Naming

Use `domain_action_result`, for example `run_session_completed` or `generation_map_rejected`.

## Initial events

| Event | Required properties |
|---|---|
| `tutorial_step_completed` | `step_id`, `elapsed_bucket` |
| `run_session_started` | `seed_hash`, `mode`, `content_version` |
| `signal_placement_completed` | `signal_id`, `sector_index`, `result` |
| `lantern_state_changed` | `reason`, `lanterns_remaining`, `sector_index` |
| `lastlight_activation_completed` | `sector_index`, `charge_bucket` |
| `run_session_completed` | `result`, `duration_bucket`, `score_bucket`, `lanterns_remaining` |
| `generation_map_rejected` | `reason`, `attempt_bucket`, `generator_version` |

Use a one-way truncated hash of the seed for production analytics; preserve the full seed only in explicit local debug reports.

## Product questions

- Do players understand the shared signal rule?
- Where do first-run players fail or abandon?
- Do risky routes create more voluntary replays?
- Does procedural variety remain fair across seeds?


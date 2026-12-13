# Tiers and presets

## Choosing a preset

| Preset | Use for |
| --- | --- |
| `complex` | Difficult reasoning, architecture and consequential decisions |
| `default` | General implementation, coordination, advice and everyday judgment |
| `lightweight` | Straightforward implementation and routine, mechanical tasks |
| `exploration` | High-volume reading with little judgment, such as searching, tracing, inventorying or extracting facts |
| `code-review` | Independent technical review of code changes |

For `exploration`, favor low input costs and reliable comprehension. Bound Terra assignments and check coverage, as it can stop early on long tasks. For interpretation, synthesis or evaluation, choose `default` or `complex` based on the judgment required.

Use the `code-review` model and effort for the fresh product fidelity reviewer. Keep the two assignments distinct.

## Tiers

Tiers mix Claude and Codex models. Start each thread on the provider its model belongs to.

| Preset | `cost-optimized` | `default` | `performance-optimized` | `max-performance` |
| --- | --- | --- | --- | --- |
| `complex` | gpt-6.3-astra · medium | gpt-6.3-astra · high | gpt-6.3-astra · xhigh | gpt-6.3-astra · max |
| `default` | gpt-6.3-astra · low | gpt-6.3-astra · medium | gpt-6.3-astra · high | gpt-6.3-astra · xhigh |
| `lightweight` | gpt-6.1-terra · medium | gpt-6.3-astra · low | gpt-6.3-astra · medium | gpt-6.3-astra · medium |
| `exploration` | gpt-6.1-terra · medium | gpt-6.1-terra · high | gpt-6.3-astra · low | gpt-6.3-astra · medium |
| `code-review` | claude-opus-5-5 · medium | claude-opus-5-5 · high | claude-opus-5-5 · xhigh | claude-opus-5-5 · max |

## Persistent mode

Where the provider selection allows GPT-6.3 Astra, the coordinator can choose `persistent` in place of fixed effort for a worker whose next attempt depends on feedback from earlier attempts. Give it a concrete target, scope, verification method and stopping condition. Stop when the target is met or progress is blocked. Keep routine integration, coordination and reviews on fixed effort.

- `cost-optimized` and `default` require an explicit user request for Persistent.
- `performance-optimized` allows it for substantial work likely to need many attempts. `max-performance` prefers it for that work.
- Limit automatic use to one concurrent Persistent worker across the workflow.

## Rules

- Use the tier the user selected. If a model isn't available, say so and ask; don't silently substitute another.
- The user can switch tiers mid-workflow. Log a `note` in the directory. Agents already running keep their settings, and new agents use the new tier.
- If the user supplies their own tier definitions, use them and mention the override in the recap.

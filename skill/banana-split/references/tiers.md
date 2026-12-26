# Tiers and presets

## Choosing a preset

| Preset | Use for |
| --- | --- |
| `coordinator` | The root coordinator and other agents responsible for dividing work, writing briefs and integrating results |
| `complex` | Architecture, difficult technical tradeoffs and changes that must preserve subtle behavior across modules |
| `default` | General implementation, tests, reproducible debugging and integration |
| `ui-design` | Visual hierarchy, interaction design, polished UI implementation and in-context copy |
| `product` | Product direction, messaging across a user journey and fresh product fidelity review |
| `lightweight` | Straightforward implementation and routine, mechanical tasks |
| `exploration` | Bounded searches, inventories and fact extraction |
| `repo-trace` | Read-only investigation of how behavior works across modules |
| `code-review` | Independent technical review of code changes |

Use `exploration` to list where a preference is read. Use `repo-trace` to explain how that preference reaches the UI after a restart. Ask for file and line references and any gaps in coverage. Keep Terra assignments bounded and check for omissions.

Choose the `code-review` row by the author of the highest-risk change. Use Astra to review Opus work and Opus to review other work. Give product fidelity to a separate, fresh `product` reviewer. If that reviewer needs to trace the same behavior, include the trace in the review.

## Tiers

Start each thread on the provider its model belongs to. In T3 Code, use these provider and effort settings.

| Models | Provider | Effort option |
| --- | --- | --- |
| Astra, Terra | `codex` | `reasoningEffort` |
| Opus, Sonnet | `claudeAgent` | `effort` |
| Neon | `antigravity` | `thought_level` |

Use standard Codex speed (`serviceTier=default`) unless the user requests otherwise.

| Preset | `cost-optimized` | `default` | `performance-optimized` | `max-performance` |
| --- | --- | --- | --- | --- |
| `coordinator` | claude-opus-5-6 · low | claude-opus-5-6 · medium | claude-opus-5-6 · high | claude-opus-5-6 · high |
| `complex` | claude-opus-5-6 · medium | claude-opus-5-6 · high | claude-opus-5-6 · xhigh | claude-opus-5-6 · max |
| `default` | gpt-6.3-astra · medium | gpt-6.3-astra · medium | gpt-6.3-astra · high | gpt-6.3-astra · xhigh |
| `ui-design` | gpt-6.3-astra · medium | gpt-6.3-astra · high | gpt-6.3-astra · high | gpt-6.3-astra · xhigh |
| `product` | gemini-4-neon · medium | gemini-4-neon · high | gemini-4-neon · high | gemini-4-neon · xhigh |
| `lightweight` | gpt-6.1-terra · medium | gpt-6.3-astra · low | gpt-6.3-astra · medium | gpt-6.3-astra · medium |
| `exploration` | gpt-6.1-terra · medium | claude-sonnet-5-6 · low | gpt-6.3-astra · medium | gpt-6.3-astra · medium |
| `repo-trace` | gemini-4-neon · high | gemini-4-neon · high | gemini-4-neon · xhigh | gemini-4-neon · xhigh |
| `code-review` | claude-opus-5-6 · low | claude-opus-5-6 · medium | claude-opus-5-6 · high | claude-opus-5-6 · xhigh |
| `code-review` of Opus work | gpt-6.3-astra · medium | gpt-6.3-astra · high | gpt-6.3-astra · high | gpt-6.3-astra · xhigh |

## Single-provider tiers

The optional Codex-only and Claude-only tables keep their original five presets. When using either table, use its `default` for coordination, UI design and product planning, `exploration` for repository traces, and `code-review` for both review assignments. Keep the reviewers separate and stay on the requested provider.

## Persistent mode

Where the provider selection allows GPT-6.3 Astra, the coordinator can choose `persistent` in place of fixed effort for a worker whose next attempt depends on feedback from earlier attempts. Give it a concrete target, scope, verification method and stopping condition. Stop when the target is met or progress is blocked. Keep routine integration, coordination and reviews on fixed effort.

- `cost-optimized` and `default` require an explicit user request for Persistent.
- `performance-optimized` allows it for substantial work likely to need many attempts. `max-performance` prefers it for that work.
- Limit automatic use to one concurrent Persistent worker across the workflow.

## Rules

- Use the tier the user selected. If a model or effort is unavailable, tell the user and ask before substituting another.
- The user can switch tiers mid-workflow. Log a `note` in the directory. Agents already running keep their settings, and new agents use the new tier.
- If the user supplies their own tier definitions, use them and mention the override in the recap.

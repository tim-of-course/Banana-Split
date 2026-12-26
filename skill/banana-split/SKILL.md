---
name: banana-split
description: Coordinate larger workflows across independent agent threads when more than 3 total agents would be useful, counting the host. For 3 or fewer, work directly or use standard subagents.
---

# Banana Split

## When to use Banana Split

Estimate the useful team size for the whole task before starting a workflow. Count the host and each distinct coordinator, worker and reviewer once across all stages and depths. Only count a coordinator if the work itself benefits from one.

- **3 or fewer total agents** — Work directly or use standard subagents. A host with two helpers fits here. Skip the Banana Split directory, tiers and coordination steps.
- **4 or more total agents** — Use Banana Split. For example, a host, coordinator, implementer and independent reviewer make four. Keep all branches in the same workflow, even when an individual assignment is small.

Asking for parallel work alone doesn't determine the team size. Respect the user's choice of subagent system.

## Starting agents

- Within Banana Split, give each agent an independent thread that can exchange messages with its parent. Use the environment's full-thread tools in place of built-in subagents.
- **In T3 Code, start the root coordinator and all descendants with `delegate_task`**, using its `target` controls for provider, model, reasoning effort and service tier. Its children are full threads (`childThreadId`) that stay out of the user's sidebar, can delegate further, and return their result to their parent when their turn ends.
- Use `t3_thread_launch` only when a child should appear as its own top-level thread.
- If the required thread or delegation tools aren't available, tell the user and ask how to proceed. Don't silently fall back to built-in provider subagents.
- Do not use one-shot delegation that can't be messaged afterward for agents that need back-and-forth, review or later contact. A one-shot tool is fine only for fire-and-forget work where the returned result is all that's needed.
- **Context source.** For a fresh child, start a new thread with a standalone brief. For a child that should inherit context, *fork* the parent's thread; don't paste a summary into a fresh one. A fork carries the parent's model unless the forking tool lets you change it. In T3 Code, don't fork the host thread for the root coordinator—use `delegate_task` with a standalone brief so it reports back as a delegated child rather than a top-level thread.
- Choose each agent's model and effort from the selected [tier](#tiers).

## Starting a workflow (host)

1. Choose a workflow ID: a short slug plus the date, e.g. `onboarding-review-2026-10-20`.
2. Create the directory at `<workspace>/.banana-split/<workflow-id>/directory.md` (format below). Results and scratch files from agents may go in the same folder.
3. Prepare a standalone brief for the **root coordinator**. Include the original goal, scope, file ownership, command and edit permissions, tier, deadline and expected result.
4. Start the root with the `coordinator` preset. The host stays available for user decisions and the final report. When scope changes, tell the coordinator what changed and what still applies. The coordinator updates all affected workers and reviewers.

## Writing a brief

Every brief must stand on its own and include:

- **Objective**: one specific sentence first, because it often becomes the thread title.
- **Ownership**: what the agent owns, and what it must not touch.
- **Done means**: the concrete result to submit, and where it goes.
- **Reporting** — Give the parent's role, how to report back, the workflow ID and the directory path. Workers get their immediate parent's thread ID. In T3 Code, include the host's thread ID **only** in the root coordinator's brief for urgent blockers. Keep it out of `directory.md` and worker briefs.
- **Context**: whether the agent was forked or started fresh, plus anything a fresh agent needs.
- **Constraints**: the user's restrictions, carried down from the parent's own brief.

For substantive product work, carry the original goal through each relevant handoff. Link or quote the user's decisions, spec passages and reference implementations that apply. Keep proposals distinct from user decisions. Give a concrete example of what the user does, what the system handles automatically and what the user should observe. Flag plausible substitutes that would miss the goal.

## Messages

Open thread-ID messages with a header so the recipient can reply without looking anything up:

```
[banana-split <workflow-id>] from <role> (<thread-id>) · directory: <path>
```

- **Host messaging in T3 Code.** Sending `t3_thread_send` to the host triggers a user-facing reply. The root coordinator returns its results and any remaining escalations through its normal `delegate_task` response. Only the root coordinator may message the host with `t3_thread_send`, and only for an urgent user decision or blocker that cannot wait for running workers to finish.
- **Coordinator and workers use thread-ID messaging.** The coordinator and all agents below it message one another directly by thread ID (`t3_thread_send`). Messaging an idle agent wakes it. Deeper agents must route host-bound escalations through their parent/coordinator rather than contacting the host.
- **Host-to-child follow-ups in T3 Code.** When the host needs to send revision feedback, answer a child's escalation, or issue controls (*Freeze*, *Switch tier*), it messages its direct child's `childThreadId` via `t3_thread_send` (which wakes a finished child as a new delegated turn), or uses `task_cancel` to stop a running subtree.
- **Outside T3**, use the available full-thread messaging mechanism.
- Keep messages self-contained. The recipient may be busy, may have lost track of the topic, or may be a fresh thread.
- **A question creates an obligation.** If someone asks you something, answer before you finish, even if the answer is "I don't know; ask <id>."

## Behaviour expected of every agent

- **Delegate where it helps.** Give each worker a complete assignment. Workers may delegate further when a part of their assignment deserves its own thread. If an Astra worker needs to split its assignment, have the coordinator write the new briefs. Keep work local when that is faster.
- **Record when you act.** Append a line to the directory when you spawn a child (you know its ID), change status, submit, accept or finish. Don't save logging for the end.
- **Don't poll.** After delegating, do any useful independent work, then end your turn. Whoever has news will message you (or, for the host's `delegate_task` children, T3 will wake the host when the child returns). Check in on a child only if it has clearly gone silent past a reasonable time.
- **Review your children.** A child submits its result to its parent. The parent checks it against the brief and either **accepts** it or sends **specific revision feedback**, and the child revises and resubmits. A child is not done until its parent accepts. Review only your direct children; trust them to have reviewed theirs.
- **Escalate judgment calls.** If an action falls outside your brief or authority (destructive changes, scope expansion, new permissions, spending), message your parent with what you want to do and why. Parents decide within the user's instructions and escalate to the host only when the user's intent is unclear. Native tool approval prompts still go to the user as usual.
- **Before you finish**, check that every child is accepted or cancelled, every question you were asked is answered, and your directory lines are current. Submit to your parent. The root reports to the host what the user will notice, what remains unresolved and what was tested.
- **Report honestly.** Every submission states its outcome as `success`, `partial`, `blocked` or `failed`, with a summary, evidence and any open issues. Never upgrade a partial result to success.
- **Stay in your lane.** Agents share the workspace. Edit only what your brief gives you, and coordinate through the owner for anything else.

## The directory

The directory is an append-only Markdown file. Agents only append and never rewrite another agent's lines. An agent's current status is its latest line.

```markdown
# <workflow objective>

workflow: <workflow-id> · host: <host-label-or-thread-id> · tier: <tier> · started: <date>

## Log
- <time> | <thread-id> | spawned | parent=<parent-id> role="<one line>" provider=<p> model=<m> effort=<e> context=fresh|forked
- <time> | <thread-id> | working | <what it's doing>
- <time> | <thread-id> | waiting | on <thread-id(s)>: <for what>
- <time> | <thread-id> | submitted | <outcome>: <one line> · result: <path or summary>
- <time> | <parent-id> | revise | <child-id>: <one line>
- <time> | <parent-id> | accepted | <child-id>
- <time> | <thread-id> | done | <outcome>
- <time> | <thread-id> | cancelled | by <thread-id>: <reason>
- <time> | <thread-id> | note | <anything notable: a tier switch, a failure, an escalation>
```

In T3 Code, write `host` as a label (not the host's thread ID) in the header and in `parent=host` entries so workers cannot accidentally `t3_thread_send` to the host; still record every child's `childThreadId` so the coordinator, workers and host can message one another as allowed. The parent writes the `spawned` line, and after that each agent writes its own lines. If the session restarts or a new session takes over, read the directory and message the relevant child threads by ID to continue.

## Host loop

- **Stay quiet until there's a reason to speak.** Don't poll or post repetitive progress replies while delegated work is running; end your turn and let T3 wake you when a direct child returns with a blocker, a decision, or its final result (or when the root coordinator escalates an urgent blocker). If the user asks for status (or a blocker arrives), read the directory and summarize concisely—1-2 sentences if work is unfinished and nothing needs user input.
- Handle escalations promptly. Ask the user only when their instructions don't already settle the question.
- **Controls the user may request:**
  - *Freeze*: tell coordinators/children to stop spawning new children.
  - *Cancel*: stop the subtree (`task_cancel` in T3, or tell agents in the subtree to stop), and log `cancelled`. Cancellation does not undo changes already made.
  - *Switch tier*: log a `note` and tell coordinators. Only new agents and later turns use the new tier.
- **Product fidelity review.** For substantive product changes, have the coordinator assign a fresh `product` reviewer, separate from technical review and earlier planning. The reviewer derives expected behavior from original sources and user corrections before seeing completion claims, then traces the user's scenario across assignments. Look for hidden manual steps, mocks that perform required work, disabled defaults, missing dependencies and tests that change the workflow. Where useful, try a realistic case that could disprove a key claim. Summarize user-visible gaps and the evidence for them.
- **Finishing.** Verify the integrated result against the user's original goal and scenario. Complete remaining authorized work. Keep the answer brief and self-contained. Lead with consequential gaps. Say what the evidence shows and what remains unverified. Distinguish implementation, local or simulated tests, real integration, user acceptance and production behavior. Explain outstanding decisions and distinguish recommendations from confirmed user choices.

## Workflow recap

Append a short recap to `directory.md`. Record the root's outcome and thread ID, tiers and switches, and notable revisions, failures, escalations or cancellations. Count distinct agents across all depths by model and effort, listing the root separately. Include the host's model and effort if known. Summarize this for the user only on request.

## Tiers

The user selects the workflow tier. If unspecified, use the `default` tier. Map "cheap" or "cost optimized" to `cost-optimized`, "high performance" to `performance-optimized`, and "max" or "maximum performance" to `max-performance`.

Before starting the root coordinator, read [references/tiers.md](references/tiers.md) for model assignments, reasoning effort, provider-specific options and Astra Persistent. Each parent chooses a preset for the assignment within the selected tier. Presets apply to delegated threads. The user's existing conversation remains the host.

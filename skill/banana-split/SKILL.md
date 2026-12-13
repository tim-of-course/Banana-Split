---
name: banana-split
description: Use Banana Split whenever you would use subagents, multiple agents, parallel workers, delegated workers, or supervised agent coordination, including across Claude and Codex. It replaces all other subagent systems (Codex subagents and Claude's Agent/Task subagents) unless the user explicitly asks for a different sub agent system.
---

# Banana Split

A Banana Split workflow is a tree of agents. Each agent is its own **full thread**, it can create children, and agents coordinate through messages. A shared **directory** file records who exists, what each agent is doing and where things stand. The user's conversation stays the cockpit.

## Starting agents

- Every agent is a full thread, started with whatever thread tools this environment offers: T3 `delegate_task`, launch or fork, Codex threads, Claude sessions, or a CLI.
- Banana Split **replaces** the built-in provider subagent systems for any delegation, whether or not the user names Banana Split. Do **not** use Codex's built-in subagent tools (`spawn_agent`, `send_message`, `wait_agent` and similar) or Claude's Agent/Task subagents, unless the user explicitly asks for them.
- **In T3 Code, start all delegated children with `delegate_task`**, using its `target` controls for provider, model, reasoning effort and service tier. Its children are full threads (`childThreadId`) that stay out of the user's sidebar, can delegate further, and return their result to their parent when their turn ends.
  - For anything beyond a couple of assignments, the host starts a **root coordinator** with `delegate_task`. For very small work, the host may coordinate directly and start one or two `delegate_task` children instead.
  - The root coordinator and its descendants also start their workers with `delegate_task`.
- Use `t3_thread_launch` only when a child should appear as its own top-level thread.
- If the required thread or delegation tools aren't available, tell the user and ask how to proceed. Don't silently fall back to built-in provider subagents.
- Do not use one-shot delegation that can't be messaged afterward for agents that need back-and-forth, review or later contact. A one-shot tool is fine only for fire-and-forget work where the returned result is all that's needed.
- **Context source.** For a fresh child, start a new thread with a standalone brief. For a child that should inherit context, *fork* the parent's thread; don't paste a summary into a fresh one. A fork carries the parent's model unless the forking tool lets you change it. In T3 Code, don't fork the host thread for the root coordinator—use `delegate_task` with a standalone brief so it reports back as a delegated child rather than a top-level thread.
- Mix providers freely when the environment allows it. Choose whatever model suits the assignment (see [Tiers](#tiers)).

## Starting a workflow (host)

1. Choose a workflow ID: a short slug plus the date, e.g. `onboarding-review-2026-10-20`.
2. Create the directory at `<workspace>/.banana-split/<workflow-id>/directory.md` (format below). Results and scratch files from agents may go in the same folder.
3. For anything beyond a couple of assignments, start a **root coordinator** with `delegate_task` so that the user's conversation stays free for decisions and the final report. For very small work, the host may coordinate directly by starting one or two `delegate_task` children.
4. Carry every user requirement into the initial brief(s): scope, file ownership, permitted commands, read-only or not, tier, deadline, and what to return. The root carries them into its children's briefs.

## Writing a brief

Every brief must stand on its own and include:

- **Objective**: one specific sentence first, because it often becomes the thread title.
- **Ownership**: what the agent owns, and what it must not touch.
- **Done means**: the concrete result to submit, and where it goes.
- **Reporting**: the parent's role, how to report back, the workflow ID and the directory path. For the coordinator's children and deeper agents, include the parent's thread ID and **never** pass the host's thread ID. For direct children of the host in T3 Code, instruct them to return results via their normal `delegate_task` turn response; include the host's thread ID **only** in the root coordinator's brief (never in `directory.md` or worker briefs), strictly for urgent user-relevant blockers that cannot wait for other running workers to finish.
- **Context**: whether the agent was forked or started fresh, plus anything a fresh agent needs.
- **Constraints**: the user's restrictions, carried down from the parent's own brief.

For substantive product work, carry the original goal through each relevant handoff. Link or quote the user's decisions, spec passages and reference implementations that apply. Keep proposals distinct from user decisions. Give a concrete example of what the user does, what the system handles automatically and what the user should observe. Flag plausible substitutes that would miss the goal.

## Messages

Open thread-ID messages with a header so the recipient can reply without looking anything up:

```
[banana-split <workflow-id>] from <role> (<thread-id>) · directory: <path>
```

- **Host messaging in T3 Code (no routine steers).** Sending `t3_thread_send` to the host thread steers it and triggers a user-facing reply, so **never** use it for progress updates, milestones, or final results. Direct children of the host (the root coordinator, or the 1–2 direct children in host-coordinated work) report final results—and any escalation when no subagents are still live—through their normal `delegate_task` turn response. **Exception:** because T3 holds a coordinator in `waiting_for_children` while its own subagents are still running, the **root coordinator only** may use `t3_thread_send` to the host for an urgent, user-relevant blocker or decision that cannot wait for other running workers to finish.
- **Coordinator and workers use thread-ID messaging.** The coordinator and all agents below it message one another directly by thread ID (`t3_thread_send`). Messaging an idle agent wakes it. Deeper agents must route host-bound escalations through their parent/coordinator rather than contacting the host.
- **Host-to-child follow-ups in T3 Code.** When the host needs to send revision feedback, answer a child's escalation, or issue controls (*Freeze*, *Switch tier*), it messages its direct child's `childThreadId` via `t3_thread_send` (which wakes a finished child as a new delegated turn), or uses `task_cancel` to stop a running subtree.
- **Outside T3**, use the available full-thread messaging mechanism.
- Keep messages self-contained. The recipient may be busy, may have lost track of the topic, or may be a fresh thread.
- **A question creates an obligation.** If someone asks you something, answer before you finish, even if the answer is "I don't know; ask <id>."

## Behaviour expected of every agent

- **Delegate generously, and go deep when it helps.** When a piece of work deserves its own focus, give it its own thread. Children may delegate further; don't hesitate to build depth or breadth when the work calls for it. Don't delegate what is faster to do yourself.
- **Record when you act.** Append a line to the directory when you spawn a child (you know its ID), change status, submit, accept or finish. Don't save logging for the end.
- **Don't poll.** After delegating, do any useful independent work, then end your turn. Whoever has news will message you (or, for the host's `delegate_task` children, T3 will wake the host when the child returns). Check in on a child only if it has clearly gone silent past a reasonable time.
- **Review your children.** A child submits its result to its parent. The parent checks it against the brief and either **accepts** it or sends **specific revision feedback**, and the child revises and resubmits. A child is not done until its parent accepts. Review only your direct children; trust them to have reviewed theirs.
- **Escalate judgment calls.** If an action falls outside your brief or authority (destructive changes, scope expansion, new permissions, spending), message your parent with what you want to do and why. Parents decide within the user's instructions and escalate to the host only when the user's intent is unclear. Native tool approval prompts still go to the user as usual.
- **Before you finish**, check that every child is accepted or cancelled, every question you were asked is answered, and your directory lines are current. Then submit to your parent; the root (or a direct child in host-coordinated work) submits to the host.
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
- **Product fidelity review.** For substantive product changes, assign a fresh reviewer, directly or through the coordinator, to check the integrated result separately from code quality. The reviewer derives expected behavior from original sources before seeing completion claims, then traces the user's scenario across assignments. Look for hidden manual steps, mocks that perform required work, disabled defaults, missing dependencies and tests that change the workflow. Where useful, try a realistic case that could disprove a key claim.
- **Finishing.** Verify the integrated result against the user's original goal and scenario. Complete remaining authorized work. Keep the answer brief and self-contained. Lead with consequential gaps. Say what the evidence shows and what remains unverified. Distinguish implementation, local or simulated tests, real integration, user acceptance and production behavior. Explain outstanding decisions and distinguish recommendations from confirmed user choices.

## Workflow recap

Append a short recap to `directory.md`. Record the root's outcome and thread ID (or each direct child's if the host coordinated), tiers and switches, and notable revisions, failures, escalations or cancellations. Count distinct agents across all depths by model and effort, listing the root separately. Include the host's model and effort if known. Summarize this for the user only on request.

## Tiers

The user selects the workflow tier. If unspecified, use the `default` tier. Map "cheap" or "cost optimized" to `cost-optimized`, "high performance" to `performance-optimized`, and "max" or "maximum performance" to `max-performance`.

The parent chooses a preset for each assignment within that tier. Use the `default` preset for the root coordinator unless the user says otherwise. See [references/tiers.md](references/tiers.md) for model assignments, reasoning effort and when to use Astra Persistent.

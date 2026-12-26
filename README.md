# Banana Split

Banana Split is a standalone skill for **larger workflows that benefit from four or more agents, including the host**. Agents work in independent threads, exchange messages, delegate tasks and review each other's work. A shared directory file records the workflow in your workspace.

Banana Split was previously a Codex plugin. The current skill works in environments that can start and message independent threads, including across Claude Code, Codex and Antigravity. It needs no Banana Split plugin, runtime, or MCP server. Available thread tools and models depend on your environment.

Banana Split works best in **T3 Code** for better thread management and cross-agent orchestration. You can also use it elsewhere when your environment supports the required threads and messaging.

## Install

Clone the repository and run the installer to symlink (or junction on Windows) `skill/banana-split` into Codex (`~/.agents/skills`), Claude Code (`~/.claude/skills`), and Antigravity (`~/.gemini/config/skills`). Because each tool points directly at your clone, running `git pull` updates every provider at once.

**macOS / Linux:**

```sh
git clone https://github.com/tim-of-course/Banana-Split.git ~/Banana-Split
bash ~/Banana-Split/install.sh
```

**Windows (PowerShell):**

```powershell
git clone https://github.com/tim-of-course/Banana-Split.git "$env:USERPROFILE\Banana-Split"
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Banana-Split\install.ps1"
```

If you previously installed Banana Split by copying folders manually, pass `--force` (`-Force` on PowerShell) to replace the old copies with links. Start a new session if the skill does not appear immediately.

If you prefer manual copies or a ZIP download, use GitHub's **Code → Download ZIP**, extract it, and copy `skill/banana-split` into whichever user skill directories you use (`~/.agents/skills`, `~/.claude/skills`, `~/.gemini/config/skills`).

## Use

Count the agents that would be useful across the whole task, including the host, coordinators, workers and reviewers. With **three or fewer**, work directly or use standard subagents. With **four or more**, use Banana Split. You can also specify which subagent system you want.

For example, a host and two helpers can use standard subagents. A larger project might need a coordinator, implementation workers and independent reviewers.

> Use Banana Split to redesign onboarding, implement the UI and backend changes, and independently review both the code and the first-time user experience.

The default mixed tier uses Opus 5.6 for coordination, Astra 6.3 for implementation and UI design, Sonnet 5.6 at low effort for routine exploration, and Gemini 4 Neon for product work and tracing behavior across modules. The conversation you start remains the host.

The skill records workflow progress under `.banana-split/` in the workspace. Its [instructions](skill/banana-split/SKILL.md) explain the workflow, and [model tiers](skill/banana-split/references/tiers.md) list the mixed-provider presets. Optional [Codex-only](tier-options/codex-only.md) and [Claude-only](tier-options/claude-only.md) tier files are available to download and provide as custom tier definitions. If the environment cannot start the required threads or models, the agent will tell you.

## License

[MIT](LICENSE). Earlier versions are available in the repository's Git history.

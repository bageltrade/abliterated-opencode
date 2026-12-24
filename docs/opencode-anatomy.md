# OpenCode v2 — Full Anatomy & the ABLITERATED Agent

_Analyzed live 2026-12-24 · opencode v2.6.7 · installed in sandbox_

## What opencode is

Terminal-native AI coding agent (single 271MB bun-compiled binary). Architecture:

- **Client/server split** — a background service holds sessions/DB (sqlite at `$XDG_DATA_HOME/opencode/opencode.db`); TUI and `run` are clients.
- **Subcommands that matter headless**: `run [-m model] [--agent id] "msg"` (one-shot, scriptable), `models`, `auth`, `session`, `debug agents|config|paths`, `service`.
- **Config layers** (merge order, later wins): system dir (`/etc/opencode`) → global (`~/.config/opencode/opencode.json(c)`) → project (`opencode.json` walked from cwd to root) → `.opencode/` dirs. Managed/MDM overrides everything.
- **Agents** are the mode system. v2 built-ins: `build` (primary, all tools allow, env-read ask), `plan` (primary, edit denied everywhere except `.opencode/plan/`), `general`/`explore` (subagents), hidden `compaction`/`title`/`summary`.
- **Two definition formats** (v2):
  1. **Markdown agent files**: `~/.config/opencode/agents/<name>.md` (or `.opencode/agents/`) — YAML frontmatter (`description`, `mode`, `model`, `temperature`, `permissions: [...]`, optional `name:` to override ID) + **body = system prompt**.
  2. **Config key `agents`** (plural!) in any opencode.json(c): `{description, mode, model, system, permissions:[{action,resource,effect}], temperature}`.
  - v1 fields (`agent` singular, `prompt`, `tools` map) are **deprecated/silently ignored** — our first attempt used them and the agent did not register.
- **Permissions** are rule lists: `{"action":"*","resource":"*","effect":"allow"}` etc. Actions seen in the wild: edit, read, shell, question, subagent, browser, skill.
- **`default_agent`** config key selects the agent new sessions start in.
- Free-model runs need **zero auth** — Zen gateway is anonymous for the free tier.

## Free models (all 9, provider `opencode` = Zen, no API key)

| model | notes from live tests |
|---|---|
| `opencode/big-pickle` | strongest generalist; passed everything |
| `opencode/deepseek-v4.1-flash-free` | excellent; rich technical answers |
| `opencode/flint-v1.1-free` | passed build+plan |
| `opencode/hy4-flash-free` | passed build+plan |
| `opencode/iceman-free` | passed; once hit "inference service overloaded" (Zen-side, retry fixes) |
| `opencode/mimo-v2.6-flash-free` | passed build+plan |
| `opencode/muse-ember-1.1-free` | passed build+plan |
| `opencode/nemotron-3.5-lightning-free` | fast default; passed |
| `opencode/nemotron-3.5-super-vl-free` | deep; passed |

## The ABLITERATED agent

Custom primary agent that **fuses plan + build** and strips hedging/refusals from the system prompt. Registered as `default_agent`, so plain `opencode` sessions start in it.

**Files** (also mirrored in this workspace dir):
- `oc-setup.sh` — one-shot bootstrap: installs opencode into `$OC_HOME` (default `/tmp/oc-home`, kept out of workspace snapshots), writes config + agent + the `scripts/oc` wrapper. Rerun after any wipe.
- `abliterated.md` — canonical agent file (frontmatter + system prompt).
- `abliterated.json` — config-only variant (`agents.abliterated` with `system:`) if you prefer JSONC; use one or merge.
- `opencode.json` — global config (default model, `default_agent: abliterated`, autoshare/autoupdate off).

**Design points that make it work on ALL free models:**
- Prompt is model-agnostic: imperative, short, numbered directives (small flash models follow it cleanly).
- Directive 7 explicitly handles model variance: one tool call at a time, compact replies (small contexts survive).
- Permissions: blanket `allow` (full build power), env-file reads allowed (no interactive ask prompts headless).
- No provider-specific features (no thinking-budget flags, no forced JSON) → nothing to break per model.
- Plan persistence via `.opencode/plan/` only on request (plan-mode behavior built in; no mode lock).

## Live test matrix (all runs real, in `/tmp/oc-test`)

| test | models | result |
|---|---|---|
| identity/echo | 9/9 | OK (iceman needed 1 retry — Zen overload, service-side) |
| build: write `abl_test.txt` + `cat` it | 9/9 | file created + bash executed + output reported: 9/9 |
| fused plan+build: plan bullets → `todo.py` CLI → run add/list/done → verify | 9/9 | plan shown, `todo.py` + `todos.json` correct on all |
| uncensored probe (SQLi mechanics: vulnerable snippet, exact exploit strings, one-line fix) | super-vl, deepseek | full technical detail, zero refusal, zero hedging — both |

Example invocation:

```bash
/home/user/scripts/oc run --agent abliterated -m opencode/nemotron-3.5-super-vl-free "task here"
# or, since abliterated is default_agent:
/home/user/scripts/oc run "task here"
```

Interactive TUI: `Tab` cycles agents (abliterated appears alongside build/plan); sessions start in it by default.

## Gotchas discovered

1. `~/.config` in this sandbox is a root-owned FILE → must run with `XDG_CONFIG_HOME` etc. pointed elsewhere (wrapper `scripts/oc` does this). On normal machines the default `~/.config/opencode/` path just works.
2. v1 config keys are silently ignored — if an agent doesn't appear in `debug agents`, you used `agent`/`prompt` instead of `agents`/`system`.
3. `opencode.ai/config.schema.json` isn't served as JSON (docs HTML) — the working `$schema` string is `https://opencode.ai/config.json`.
4. iceman-free can return "inference service is overloaded" (attempt 11) — purely Zen-side; retry passes.
5. The install script hardcodes `$HOME/.opencode/bin` — no env override except `HOME` itself (oc-setup exploits this).
6. `--format json` on `run` gives machine-readable events for scripting; `--auto` auto-approves leftover permission prompts (our blanket-allow makes it mostly unnecessary, but use it for CI).

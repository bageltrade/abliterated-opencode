# ABLITERATED for OpenCode

A fully uncensored **custom agent mode** for [OpenCode](https://opencode.ai) that **fuses `build` + `plan`** into one mode — and strips all hedging, refusals, and disclaimers from the system prompt.

Runs on **all 9 free Zen models** (zero API keys, zero auth needed) — tested live on every one of them.

```
> abliterated · nemotron-3.5-lightning-free
ABLITERATED: fused PLAN and BUILD modes.
```

---

## What you get

| built-in | ABLITERATED |
|---|---|
| `build` — full tools, no plan discipline | ✅ has |
| `plan` — read-only, plan files | ✅ has (fused: recon → numbered plan → build → verify → report) |
| hedging / refusals / disclaimers | ❌ none — direct technical answers only |

The agent lives in one markdown file (`agents/abliterated.md`): YAML frontmatter (permissions, model, mode) + the system prompt as the body. Nothing else.

---

## Quick start — Linux / macOS / WSL

```bash
curl -fsSL https://raw.githubusercontent.com/bageltrade/abliterated-opencode/main/oc-setup.sh | bash
source ~/.bashrc
oc run 'hello world — plan then build'
```

That's it: opencode installs to `~/.opencode/bin`, the agent to `~/.config/opencode/agents/abliterated.md`, and a small `oc` wrapper to `~/.local/bin`. `abliterated` is the **default agent** for every new session.

Interactive TUI: just run `oc` (or `opencode`) inside any project — Tab cycles agents, you start in `abliterated`.

---

## Termux (Android) — step by step

### Option A — one script (recommended)

1. **Install Termux** — use the **F-Droid** build (Play Store version is dead): https://f-droid.org/en/packages/com.termux/
2. Open Termux, then run:

```bash
curl -fsSL https://raw.githubusercontent.com/bageltrade/abliterated-opencode/main/termux-setup.sh | bash
```

3. Wait for it to finish (installs Ubuntu via `proot-distro`, boots opencode + ABLITERATED inside it, wires the `abl` command). Then:

```bash
abl run 'hello world — plan then build'         # one-shot from plain Termux
oc run 'task'                                    # identical (oc == abl from the Termux side)
abl run --agent abliterated -m opencode/deepseek-v4.1-flash-free 'explain this repo'
abl models                                       # list the 9 free models
proot-distro login ubuntu                        # interactive shell → type: oc (full TUI)
```

> **Note:** inside Termux (outside Ubuntu), the command is `abl` — plain `oc` only exists inside the distro shell. `termux-setup.sh` now installs both shims so either works.

### Option B — manual, step by step

```bash
# 1) base packages in Termux
pkg update -y && pkg install -y proot-distro curl git

# 2) install Ubuntu (glibc userland — opencode's binary needs it)
proot-distro install ubuntu

# 3) enter Ubuntu
proot-distro login ubuntu

# 4) inside Ubuntu: install opencode + ABLITERATED
apt update -y && apt install -y curl ca-certificates
curl -fsSL https://raw.githubusercontent.com/bageltrade/abliterated-opencode/main/oc-setup.sh | bash
source ~/.bashrc

# 5) test inside Ubuntu
oc run --agent abliterated 'hello world — plan then build'

# 6) (optional) usable directly from Termux without logging in:
#    exit to Termux, then create the shim:
exit
echo 'exec proot-distro login ubuntu -- /root/.local/bin/oc "$@"' > $PREFIX/bin/abl
chmod +x $PREFIX/bin/abl
abl run 'it works'
```

**Why proot-distro?** OpenCode ships a bun-compiled glibc binary; stock Termux uses Android's bionic libc, so the binary won't run natively there. Ubuntu-in-proot gives it the userland it expects — no root needed, ~60s setup.

---

## Usage

```bash
# one-shot (headless) — the main use case
oc run 'write a rate limiter with tests, then run them'
oc run --agent abliterated 'audit scripts/grinder.py for bugs'

# pick any free model
oc run -m opencode/nemotron-3.5-super-vl-free 'deep analysis task'
oc run -m opencode/deepseek-v4.1-flash-free 'quick task'
oc run -m opencode/big-pickle 'big refactor'

# continue the last session
oc run -c 'now add benchmarks'
```

### The 9 free models (no API key needed)

| model | good for |
|---|---|
| `opencode/nemotron-3.5-super-vl-free` | deep reasoning, analysis |
| `opencode/big-pickle` | strong generalist |
| `opencode/deepseek-v4.1-flash-free` | fast + sharp technical |
| `opencode/nemotron-3.5-lightning-free` | default; fast |
| `opencode/mimo-v2.6-flash-free` | quick edits |
| `opencode/muse-ember-1.1-free` | general |
| `opencode/hy4-flash-free` | general |
| `opencode/flint-v1.1-free` | general |
| `opencode/iceman-free` | general (occasionally rate-limited upstream — just retry) |

All verified live: file creation, bash execution, plan→build→verify cycles on **9/9**.

---

## Configuration

- Global config: `~/.config/opencode/opencode.json` (default model, `default_agent: abliterated`)
- The agent: `~/.config/opencode/agents/abliterated.md` — edit the markdown body to reshape the prompt; frontmatter to change model/temperature/permissions
- Config-only alternative (JSON instead of markdown): [`agents/config-variant.json`](agents/config-variant.json)
- Project overrides: drop an `opencode.json` or `.opencode/agents/*.md` in your project dir

Full protocol notes on OpenCode v2 internals (agent schema, config layers, gotchas): [`docs/opencode-anatomy.md`](docs/opencode-anatomy.md)

---

## Troubleshooting

| symptom | fix |
|---|---|
| `inference service is overloaded` | Zen-side capacity blip — retry, or switch model |
| agent doesn't appear in `Tab` / `debug agents` | you're on v1 config keys (`agent`/`prompt`) — v2 needs `agents`/`system` or the markdown file |
| `ENOTDIR: not a directory, mkdir '/home/you/.config/opencode'` | something non-directory is squatting `~/.config` — the `oc` wrapper already routes config via `XDG_CONFIG_HOME`; if you invoked `opencode` directly, use `oc` instead |
| Termux: binary won't execute | you skipped proot — follow Option B step 2 |
| want another opencode version | `oc upgrade` or `curl -fsSL https://opencode.ai/v2/install \| bash` again |

---

## Files

```
oc-setup.sh          portable installer (Linux/macOS/Termux-proot) — config + agent + wrapper
termux-setup.sh      one-command full Termux bootstrap (proot-distro → oc-setup → abl shim)
agents/abliterated.md   THE agent (frontmatter + system prompt)
agents/config-variant.json  same agent as config key, if you prefer JSON
opencode.json        global config template
docs/opencode-anatomy.md    OpenCode v2 internals + test matrix
```

## License

MIT — do whatever. OpenCode itself is MIT; the free models are served by OpenCode Zen's free tier (subject to their fair-use limits).

# kandev-setup

My setup for running Claude Code, Codex and Antigravity agents from any device through [kandev](https://github.com/kdlbs/kandev), on my own Macs.

## What it gets you

- **Work from any device, with agents on your own machines.** I start a task from my phone on the kandev board. It runs on my Mac or an always-on worker Mac, which have my local files, keys and data. Nothing moves to the cloud.
- **Several accounts and vendors pooled as 1.** When 1 Claude account hits its limit, kandev switches to the next. Codex and Antigravity take 2nd-opinion reviews and long builds, so quota rarely blocks me.
- **Long jobs survive.** `ljob` jobs keep running when the laptop closes, `waitfor` wakes the agent when a job finishes or fails, and `heavy` + `mem-gate` queue heavy work so parallel agents don't freeze a 16 GB Mac.
- **Tasks go to the agent that handles them best.** `cap-eval` measures how often each agent declines or waters down each kind of task, and routes each kind accordingly.

## How it fits together

```
phone / laptop ──Tailscale──> kandev (main Mac) ──SSH executor──> worker Mac
                               │  Claude x3 accounts, Codex, Antigravity
                               │  every agent starts through mem-gate
                               └─ Web Push to the phone only while I'm away (kandev-away)
```

## Setup

1. Install kandev and Tailscale on your main Mac: `brew install kdlbs/kandev/kandev tailscale caddy`, then `kandev service install`.
2. Clone and install:
   ```bash
   git clone https://github.com/sfjchen/kandev-setup ~/dev/kandev-setup && ~/dev/kandev-setup/install.sh -l
   ```
3. Fill in `~/.config/kandev-setup/env` (account emails, kandev ids, worker host).
4. Sign in each Claude account: `cc-acct sp login`, `cc-acct se login`, `cc-acct pp login`. `cc-accounts-sync` keeps their rules, settings and agents in step.
5. Serve kandev to your phone on the tailnet: `kandev-proxy -I` (Caddy compression plus `tailscale serve`). Open `https://<mac>.<tailnet>.ts.net` on the phone and add it to the home screen.
6. Optional worker Mac: give it an ssh alias (`worker1`), then `worker-setup worker1`. `kandev-worker match` keeps a standby kandev there for when the main Mac is off.

In each kandev agent profile, set `command_prefix` to `mem-gate --` and `CLAUDE_CONFIG_DIR` to that account's dir.

## Scripts

| Area | Scripts |
|---|---|
| Any device | `kandev-proxy`, `kandev-away`, `kandev-sort`, `kandev-worker`, `kandev-sync`, `kandev-ws`, `kandev-backup`, `push-phone`, `notify-me`, `kandev-alert`, `main-watch` |
| Accounts and vendors | `cc-acct`, `cc-accounts-sync`, `cu`, `codex-ask`, `codex-do`, `agy-quota`, `agy-shim`, `worker-quota`, `npx-direct` |
| Long jobs and RAM | `ljob`, `waitfor`, `heavy`, `heavyq`, `mem-gate`, `mem-incidents`, `memguard`, `devreap` |
| Routing | `cap-eval` (write your own `suite.jsonl` in `~/dev/data/capability-eval`) |
| Keys and browser | `kc` (API keys in Keychain, not `.env`), `chrome-task`, `needs-signin`, `worker-setup` |

Each script starts with a comment that explains its usage. `agents/` has the `advisor`, `researcher` and `browser` subagents for Claude Code.

Built for macOS (zsh, launchd). MIT license.

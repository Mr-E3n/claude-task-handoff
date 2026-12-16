# task-handoff: handoff files for Claude Code

**English** | [Русский](README.ru.md)

![Claude Code](https://img.shields.io/badge/Claude%20Code-skill-D97757)
![Platforms](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux%20%7C%20SSH-informational)
![Languages](https://img.shields.io/badge/handoff-EN%20%7C%20RU-blueviolet)
![License](https://img.shields.io/badge/license-MIT-green)

A [Claude Code](https://code.claude.com) skill that makes Claude keep a **handoff file for every task**: what was done, what was decided, what is left and how to verify it. A new session (on another computer, after context compaction, or a week later) opens the file and picks up exactly where the last one stopped, with no re-explaining.

---

## Contents

- [Why](#why)
- [How it works](#how-it-works)
- [Where files are saved](#where-files-are-saved)
- [Handoff language](#handoff-language)
- [Example handoff](#example-handoff)
- [Installation](#installation)
- [Verify](#verify)
- [Update and uninstall](#update-and-uninstall)
- [Repository layout](#repository-layout)
- [FAQ](#faq)

## Why

- Session context gets compacted and details are lost.
- Work moves between a PC, a laptop and servers.
- A week later you no longer remember why something was done that way.

A handoff file fixes all three: a short note "for your future self" that Claude writes and keeps up to date on its own.

## How it works

| Part | What it does |
| --- | --- |
| `skills/task-handoff/SKILL.md` | The skill itself. Claude loads it when starting or resuming a development, debugging, refactoring or server-setup task. |
| `examples/CLAUDE.md`, `examples/CLAUDE.ru.md` | A short rule for the global `~/.claude/CLAUDE.md`, in English or Russian. Reminds Claude about handoffs in every session. |
| `examples/settings.hooks.json` | `SessionStart` and `PreCompact` hooks. When a session starts and before the context is compacted, Claude gets a reminder to create or update the handoff. |
| `install/install.sh`, `install/install.ps1` | Install all of the above with one command, never overwriting anything without a backup. |

On its own, the skill runs when Claude decides it fits the task. The CLAUDE.md rule and the hooks make sure Claude does not forget it.

## Where files are saved

| Where the session runs | Handoff folder |
| --- | --- |
| Windows / macOS, regular project | `<project>/docs/handoff/` |
| Windows / macOS, project inside a web root | `~/handoffs/<project>/` |
| Linux server over SSH | `~/handoffs/<project>/` (for root: `/root/handoffs/<project>/`) |

File name: `YYYY-MM-DD-<short-task-name>.md`.

**A handoff is never saved** in `/var/www`, `public_html`, `htdocs`, `www` or any other folder a web server serves, where anyone could open it in a browser. Passwords, tokens and keys never go into a handoff, only where they are stored.

## Handoff language

Handoffs are written in **English** by default. To get them in **Russian**, install with `--lang ru` (Linux/macOS) or `-Lang ru` (Windows). That adds the line `Handoff language: ru` to your `~/.claude/CLAUDE.md`, and the skill follows it.

You can also switch by hand: add or remove `Handoff language: ru` under the `## Handoff` section of `~/.claude/CLAUDE.md`, or of a single project's `CLAUDE.md` to change just that project. An existing handoff keeps the language it was started in.

## Example handoff

```markdown
# Fix customer portal login

- **Task** — after the update users cannot log in, error 500
- **Project** — /var/www/example/billing (srv-1)
- **Status** — in progress

## Done
- Found the cause: wrong session storage path in `config/session.php`
- Fixed the path, restarted php-fpm

## Decisions
- Kept sessions on disk rather than Redis: Redis is not installed on this server

## Next steps
- Test login with a test customer account
- Clean up old session files in /tmp

## How to verify
- `curl -I https://billing.example.com/login` → 200
- `tail -f /var/log/php-fpm/error.log` while logging in

## Gotchas
- `composer update` will overwrite the path again; move it to .env
```

## Installation

Pick any method; they can be combined.

### Method 1. Skill in your claude.ai account (works everywhere)

Skills enabled in your claude.ai account are loaded into Claude Code wherever you are signed in to that account, including on servers. Upload `skills/task-handoff/SKILL.md` (or the `skills/task-handoff` folder as a zip) in your claude.ai skill settings. For Russian handoffs, also add `Handoff language: ru` to `~/.claude/CLAUDE.md`.

### Method 2. Linux / macOS / server over SSH

```bash
git clone https://github.com/Mr-E3n/claude-task-handoff.git
cd claude-task-handoff
bash install/install.sh              # English handoffs
bash install/install.sh --lang ru    # Russian handoffs
```

The script:
1. copies the skill to `~/.claude/skills/task-handoff/`;
2. appends the rule (English or Russian) to the end of `~/.claude/CLAUDE.md`, unless it already has a `## Handoff` section;
3. on Linux, creates `~/handoffs` with mode `700`;
4. adds the hooks to `~/.claude/settings.json`: creates the file if it is missing, or merges them in with `jq` and keeps a backup `settings.json.bak.<date>`.

Options: `--lang en|ru` (default `en`), `--no-hooks` to skip step 4.

### Method 3. Windows

```powershell
git clone https://github.com/Mr-E3n/claude-task-handoff.git
cd claude-task-handoff
powershell -ExecutionPolicy Bypass -File install\install.ps1              # English
powershell -ExecutionPolicy Bypass -File install\install.ps1 -Lang ru     # Russian
```

Does the same in `%USERPROFILE%\.claude\`. Options: `-Lang en|ru`, `-NoHooks`.

### Method 4. Manually

1. Copy `skills/task-handoff/SKILL.md` to `~/.claude/skills/task-handoff/SKILL.md`.
2. Append `examples/CLAUDE.md` (or `examples/CLAUDE.ru.md` for Russian) to the end of `~/.claude/CLAUDE.md`.
3. Add the `"hooks"` block from `examples/settings.hooks.json` to `~/.claude/settings.json` as another top-level key. Don't forget the comma after the previous key.

## Verify

Restart Claude Code and in a new session run:

| Command | Expected |
| --- | --- |
| `/skills` | `task-handoff` is listed |
| `/memory` | `~/.claude/CLAUDE.md` is loaded |
| `/hooks` | `SessionStart` and `PreCompact` are present |

Then give Claude any task and check that a file appears in `docs/handoff/` or `~/handoffs/<project>/`.

## Update and uninstall

**Update:**

```bash
cd claude-task-handoff && git pull && bash install/install.sh
```

The skill is replaced with the new version; the rule and hooks are not added twice.

**Change the language later:** remove the `## Handoff` section from `~/.claude/CLAUDE.md` and run the installer again with the language you want, or just add or remove the `Handoff language: ru` line.

**Uninstall:**
1. Delete `~/.claude/skills/task-handoff/`.
2. Remove the `## Handoff` section from `~/.claude/CLAUDE.md`.
3. Remove the handoff hooks from `~/.claude/settings.json`, or restore a `settings.json.bak.*` backup.

## Repository layout

```
claude-task-handoff/
├── skills/
│   └── task-handoff/
│       └── SKILL.md              # the skill
├── examples/
│   ├── CLAUDE.md                 # rule for ~/.claude/CLAUDE.md (English)
│   ├── CLAUDE.ru.md              # rule for ~/.claude/CLAUDE.md (Russian)
│   └── settings.hooks.json       # SessionStart / PreCompact hooks
├── install/
│   ├── install.sh                # installer: Linux / macOS
│   └── install.ps1               # installer: Windows
├── LICENSE
├── README.md                     # English
└── README.ru.md                  # Русский
```

## FAQ

**Why is the handoff on a server not stored in the project?**
Server projects often live in a web root, where anyone could open the file. `~/handoffs` with mode `700` is visible only to its owner.

**Do the settings on my PC apply on a server?**
No. Over SSH, Claude Code runs on the server itself and reads the server's `~/.claude/`. So run `install.sh` once on each server, or use the claude.ai account skill (method 1).

**Should `docs/handoff/` be committed to git?**
Up to you. Committing it makes handoffs available on every machine. If you don't want that, add `docs/handoff/` to `.gitignore`.

**Claude sometimes doesn't create a handoff.**
Start the task with "keep a handoff". That reliably triggers the skill.

## License

[MIT](LICENSE)

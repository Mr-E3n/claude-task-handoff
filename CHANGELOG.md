# Changelog

## 1.1.0 — 2026-12-16

### Added
- Install as a Claude Code plugin: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `hooks/hooks.json`, plugin icon.
- Handoff language option: English by default, Russian with `--lang ru` / `-Lang ru` or `Handoff language: ru` in `CLAUDE.md`.
- `README.ru.md` with a language switcher.
- CI: shellcheck, JSON validation, PowerShell installer test.

### Fixed
- `PreCompact` hook text: its output goes into the compaction summary instructions, so it now asks the summary to keep the handoff path.
- `install.sh`: a broken `settings.json` was reported as merged and left a temp file; now it is detected and left unchanged.
- `install.sh`: `--lang` without a value exited silently; now prints an error.
- Both installers: a blank line is kept between existing `CLAUDE.md` content and the rule.
- `install.ps1`: merges into an existing `hooks` block instead of giving up; handles invalid JSON; portable paths.

## 1.0.0 — 2026-12-16

- First release: `task-handoff` skill, CLAUDE.md rule, SessionStart/PreCompact hooks, installers for Linux/macOS and Windows.

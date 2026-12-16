---
name: task-handoff
description: Use at the start of any development, debugging, refactoring or server-setup task, and when resuming one: creates and keeps updated a handoff file so another session can continue the work.
license: MIT
---

# Task handoff

For every task that changes code, config or a server, keep a handoff file that lets another Claude session continue the work with no other context.

## 1. Pick the language

- Default: **English**.
- Use **Russian** if `~/.claude/CLAUDE.md` or the project's `CLAUDE.md` contains the line `Handoff language: ru`, or the user asks for Russian.
- When continuing an existing handoff, keep the language it is already written in.

## 2. Pick the handoff folder

Decide by where the session runs:

- **Linux server (SSH session)** → `~/handoffs/<project>/` (for root: `/root/handoffs/<project>/`).
- **Windows or macOS (local PC/Mac)** → `<project-root>/docs/handoff/`, unless the project is inside a web root (see below); then use `~/handoffs/<project>/`.

`<project>` = name of the folder the session was opened in (e.g. `billing`).

**Never** save a handoff inside `/var/www`, `public_html`, `htdocs`, `www` or any other folder a web server may serve.

Create the folder if missing. On Linux: `mkdir -p ~/handoffs/<project> && chmod 700 ~/handoffs`.

## 3. At the start of the session

1. Look in the handoff folder. If there is an unfinished handoff (status not "done" / "готово") for the same work, read it and continue from it.
2. Otherwise, for a new task, create `YYYY-MM-DD-<short-task-name>.md` right away, before making changes.

## 4. File structure

English (default):

```markdown
# <Task name>

- **Task** — what needs to be done and why
- **Project** — full path to the project folder, host
- **Status** — in progress / blocked / done

## Done
- changes, with file paths

## Decisions
- what was chosen and why, which options were rejected

## Next steps
- concrete next actions

## How to verify
- commands, tests, URLs

## Gotchas
- what broke, what to watch out for
```

Russian (`Handoff language: ru`):

```markdown
# <Название задачи>

- **Задача** — что нужно сделать и зачем
- **Проект** — полный путь к папке проекта, хост
- **Статус** — в работе / заблокировано / готово

## Что сделано
- изменения с путями к файлам

## Решения
- что выбрали и почему, какие варианты отбросили

## Что осталось
- конкретные следующие шаги

## Как проверить
- команды, тесты, URL

## Подводные камни
- что сломалось, на что обратить внимание
```

## 5. Keep it current

- Update the handoff after every significant step and always before the session ends or the context is compacted.
- Never write passwords, API tokens, keys or other secrets into a handoff; write where they are stored instead.

## 6. Bootstrap on a new server (once)

In an SSH session, check `~/.claude/CLAUDE.md`. If it has no "Handoff" section, append (do not overwrite) a short rule, in the same language the user's local setup uses (English if unknown):

```markdown
## Handoff
For every task keep a handoff in ~/handoffs/<project>/ (skill task-handoff). Never save a handoff inside /var/www or any other web root. Never put passwords or tokens in it.
```

For Russian, add the line `Handoff language: ru` under the heading and write the rule in Russian.

Tell the user in one line that you added it.

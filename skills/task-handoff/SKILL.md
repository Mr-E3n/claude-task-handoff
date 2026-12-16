---
name: task-handoff
description: Use at the start of any development, debugging, refactoring or server-setup task, and when resuming one: creates and keeps updated a handoff file so another session can continue the work.
license: MIT
---

# Task handoff

For every task that changes code, config or a server, keep a handoff file that lets another Claude session continue the work with no other context.

## 1. Pick the handoff folder

Decide by where the session runs:

- **Linux server (SSH session)** → `~/handoffs/<project>/` (for root: `/root/handoffs/<project>/`).
- **Windows or macOS (local PC/Mac)** → `<project-root>/docs/handoff/`, unless the project is inside a web root (see below); then use `~/handoffs/<project>/`.

`<project>` = name of the folder the session was opened in (e.g. `billing`).

**Never** save a handoff inside `/var/www`, `public_html`, `htdocs`, `www` or any other folder a web server may serve.

Create the folder if missing. On Linux: `mkdir -p ~/handoffs/<project> && chmod 700 ~/handoffs`.

## 2. At the start of the session

1. Look in the handoff folder. If there is an unfinished handoff (status not "готово") for the same work, read it and continue from it.
2. Otherwise, for a new task, create `YYYY-MM-DD-<short-task-name>.md` right away, before making changes.

## 3. File structure

```markdown
# <Task name>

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

Write the handoff in Russian.

## 4. Keep it current

- Update the handoff after every significant step and always before the session ends or the context is compacted.
- Never write passwords, API tokens, keys or other secrets into a handoff; write where they are stored instead.

## 5. Bootstrap on a new server (once)

In an SSH session, check `~/.claude/CLAUDE.md`. If it has no "Handoff" section, append (do not overwrite) a short rule:

```markdown
## Handoff
Для каждой задачи веди handoff в ~/handoffs/<проект>/ (скилл task-handoff). Никогда не сохраняй handoff внутри /var/www или другой веб-папки. Не пиши туда пароли и токены.
```

Tell the user in one line that you added it.

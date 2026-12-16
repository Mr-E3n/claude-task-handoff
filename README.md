# task-handoff: handoff-файлы для Claude Code

![Claude Code](https://img.shields.io/badge/Claude%20Code-skill-D97757)
![Platforms](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux%20%7C%20SSH-informational)
![License](https://img.shields.io/badge/license-MIT-green)

Скилл для [Claude Code](https://code.claude.com), после которого Claude ведёт **handoff-файл по каждой задаче**: что делали, что решили, что осталось и как проверить. Новая сессия (на другом компьютере, после сжатия контекста или через неделю) открывает файл и продолжает с того же места, ничего не переспрашивая.

> 🇬🇧 **English:** a Claude Code skill that makes Claude keep a per-task handoff file (done / decisions / next steps / how to verify), so any later session can pick up the work. Local projects store handoffs in `<project>/docs/handoff/`, SSH servers in `~/handoffs/<project>/`, never inside a web root. Install with `install/install.sh` or `install/install.ps1`.

---

## Содержание

- [Зачем](#зачем)
- [Как это работает](#как-это-работает)
- [Куда сохраняются файлы](#куда-сохраняются-файлы)
- [Пример handoff-файла](#пример-handoff-файла)
- [Установка](#установка)
- [Проверка](#проверка)
- [Обновление и удаление](#обновление-и-удаление)
- [Структура репозитория](#структура-репозитория)
- [FAQ](#faq)

## Зачем

- Контекст сессии сжимается, и детали теряются.
- Работа переезжает между PC, MacBook и серверами.
- Через неделю уже не помнишь, почему сделал именно так.

Handoff-файл решает все три проблемы: это короткая записка «для следующего себя», которую Claude пишет и обновляет сам.

## Как это работает

| Часть | Что делает |
| --- | --- |
| `skills/task-handoff/SKILL.md` | Сам скилл. Claude подключает его, когда начинает или продолжает задачу по разработке, отладке, рефакторингу или настройке сервера. |
| `examples/CLAUDE.md` | Короткое правило для глобального `~/.claude/CLAUDE.md`. Напоминает про handoff в каждой сессии. |
| `examples/settings.hooks.json` | Хуки `SessionStart` и `PreCompact`. При старте сессии и перед сжатием контекста Claude получает напоминание создать или обновить handoff. |
| `install/install.sh`, `install/install.ps1` | Ставят всё это одной командой и ничего не перезаписывают без бэкапа. |

Скилл сам по себе срабатывает, когда Claude решает, что он подходит к задаче. Правило в CLAUDE.md и хуки делают так, чтобы Claude про него не забывал.

## Куда сохраняются файлы

| Где запущена сессия | Папка для handoff |
| --- | --- |
| Windows / macOS, обычный проект | `<проект>/docs/handoff/` |
| Windows / macOS, проект внутри веб-папки | `~/handoffs/<проект>/` |
| Linux-сервер по SSH | `~/handoffs/<проект>/` (для root: `/root/handoffs/<проект>/`) |

Имя файла: `YYYY-MM-DD-<краткое-название-задачи>.md`.

**Handoff никогда не сохраняется** в `/var/www`, `public_html`, `htdocs`, `www` и другие папки, которые отдаёт веб-сервер, иначе его можно было бы открыть из браузера. Пароли, токены и ключи в handoff не пишутся, только где они хранятся.

## Пример handoff-файла

```markdown
# Исправить вход в личный кабинет

- **Задача** — после обновления пользователи не могут войти, ошибка 500
- **Проект** — /var/www/example/billing (srv-1)
- **Статус** — в работе

## Что сделано
- Нашёл причину: в `config/session.php` неверный путь к хранилищу сессий
- Исправил путь, перезапустил php-fpm

## Решения
- Сессии оставили в файлах, а не в Redis: Redis на сервере не установлен

## Что осталось
- Проверить вход под тестовым клиентом
- Почистить старые файлы сессий в /tmp

## Как проверить
- `curl -I https://billing.example.com/login` → 200
- `tail -f /var/log/php-fpm/error.log` при попытке входа

## Подводные камни
- После `composer update` путь снова перезапишется, его нужно вынести в .env
```

## Установка

Подходит любой из способов, их можно сочетать.

### Способ 1. Скилл в аккаунте claude.ai (работает везде)

Скиллы, включённые в аккаунте claude.ai, подтягиваются в Claude Code везде, где ты вошёл в этот аккаунт, в том числе на серверах. Загрузи `skills/task-handoff/SKILL.md` (или папку `skills/task-handoff` в zip) в настройках скиллов claude.ai.

### Способ 2. Linux / macOS / сервер по SSH

```bash
git clone https://github.com/Mr-E3n/claude-task-handoff.git
cd claude-task-handoff
bash install/install.sh
```

Скрипт:
1. копирует скилл в `~/.claude/skills/task-handoff/`;
2. дописывает правило в конец `~/.claude/CLAUDE.md`, если там ещё нет раздела `## Handoff`;
3. на Linux создаёт `~/handoffs` с правами `700`;
4. добавляет хуки в `~/.claude/settings.json`. Если файла нет, создаёт его. Если файл есть, склеивает через `jq` и сохраняет бэкап `settings.json.bak.<дата>`.

Флаг `--no-hooks` пропускает шаг 4.

### Способ 3. Windows

```powershell
git clone https://github.com/Mr-E3n/claude-task-handoff.git
cd claude-task-handoff
powershell -ExecutionPolicy Bypass -File install\install.ps1
```

Делает то же самое в `%USERPROFILE%\.claude\`. Флаг `-NoHooks` пропускает хуки.

### Способ 4. Вручную

1. Скопируй `skills/task-handoff/SKILL.md` в `~/.claude/skills/task-handoff/SKILL.md`.
2. Допиши `examples/CLAUDE.md` в конец `~/.claude/CLAUDE.md`.
3. Добавь блок `"hooks"` из `examples/settings.hooks.json` в `~/.claude/settings.json` как ещё один ключ верхнего уровня. Не забудь запятую после предыдущего ключа.

## Проверка

Перезапусти Claude Code и в новой сессии выполни:

| Команда | Что должно быть |
| --- | --- |
| `/skills` | в списке есть `task-handoff` |
| `/memory` | подхвачен `~/.claude/CLAUDE.md` |
| `/hooks` | есть `SessionStart` и `PreCompact` |

Потом дай Claude любую задачу и проверь, что появился файл в `docs/handoff/` или в `~/handoffs/<проект>/`.

## Обновление и удаление

**Обновление:**

```bash
cd claude-task-handoff && git pull && bash install/install.sh
```

Скилл перезапишется новой версией, правило и хуки повторно не добавятся.

**Удаление:**
1. Удали папку `~/.claude/skills/task-handoff/`.
2. Убери раздел `## Handoff` из `~/.claude/CLAUDE.md`.
3. Убери хуки с текстом про handoff из `~/.claude/settings.json` или верни бэкап `settings.json.bak.*`.

## Структура репозитория

```
claude-task-handoff/
├── skills/
│   └── task-handoff/
│       └── SKILL.md              # сам скилл
├── examples/
│   ├── CLAUDE.md                 # правило для ~/.claude/CLAUDE.md
│   └── settings.hooks.json       # хуки SessionStart / PreCompact
├── install/
│   ├── install.sh                # установка: Linux / macOS
│   └── install.ps1               # установка: Windows
├── LICENSE
└── README.md
```

## FAQ

**Почему на сервере handoff лежит не в проекте?**
Серверные проекты часто находятся в веб-папке, а там файл мог бы открыть кто угодно. `~/handoffs` с правами `700` видит только владелец.

**Настройки с моего PC действуют на сервере?**
Нет. По SSH Claude Code работает на самом сервере и читает серверный `~/.claude/`. Поэтому на каждом сервере нужно один раз выполнить `install.sh` или подключить скилл через аккаунт claude.ai (способ 1).

**Нужно ли коммитить `docs/handoff/` в git?**
Как удобно. Если коммитить, handoff будет доступен и на PC, и на маке. Если не нужно, добавь `docs/handoff/` в `.gitignore`.

**Claude иногда не создаёт handoff.**
Начни задачу словами «веди handoff». Это гарантированно включит скилл.

## Лицензия

[MIT](LICENSE)

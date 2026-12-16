## Handoff

For every task (development, bug fix, refactoring, server setup) keep a handoff following the `task-handoff` skill.

- Local (Windows/macOS): `<project>/docs/handoff/YYYY-MM-DD-<task>.md`
- Server (SSH): `~/handoffs/<project>/YYYY-MM-DD-<task>.md`
- Never save a handoff inside `/var/www` or any other folder served by a web server.
- Never put passwords, tokens or keys in a handoff.
- At the start of a session, read the project's latest unfinished handoff, if there is one.
- Update the handoff after every significant step and before the session ends.

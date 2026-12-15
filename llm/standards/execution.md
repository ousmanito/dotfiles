# Execution Standards

- Follow the project's documented environment. When a service or required dependency is provided by a container, treat that container as the source of truth for execution and verification.
- Prefer `docker compose exec <service>` for a relevant service that is already running. If more than one service could apply, choose the best-supported option and state the assumption.
- Use a configured shell-command adapter when the environment provides one. In this environment, RTK is configured; follow [`adapters/rtk.md`](../adapters/rtk.md) and prefix shell commands with `rtk`. In environments without RTK, run the underlying command directly.
- Avoid destructive or irreversible commands unless the user explicitly requested them.
- Do not expose secrets or sensitive data in command output or logs.

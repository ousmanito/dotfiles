# RTK — Rust Token Killer

RTK is an external CLI proxy that reduces and formats command output for coding agents. It is an execution dependency, not a harness skill, and is not installed or bundled by this repository.

Upstream project: [rtk-ai/rtk](https://github.com/rtk-ai/rtk).

## Use in this environment

RTK is installed and configured here. Prefix shell commands with `rtk`:

```bash
rtk git status
rtk cargo test
rtk npm run build
rtk pytest -q
```

Use the unwrapped command only through `rtk proxy <command>` when raw output is required.

## RTK diagnostics

```bash
rtk --version
rtk gain
which rtk
```

For usage and installation details, consult the upstream project documentation.

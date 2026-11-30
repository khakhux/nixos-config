# AGENTS.md — NixOS Config

Personal NixOS flake. Active hosts: `currolaptop` (WSL2), `mininas` (server), and `minipc-n150` (desktop). See [hosts/README.md](hosts/README.md) for the inventory; other hosts may be legacy or incomplete. Live configuration is in `hosts/` and shared modules; much of `modules/` is library/template code.

## Before changing or applying configuration

- For any host-specific evaluation, build, test, or apply, run `hostname` first and confirm it matches the intended active flake target. Do not infer the current host from prior context.
- Before changing a shared module, trace its imports across active hosts and state which hosts will receive the change. Keep host-only settings in that host's configuration.
- There is no CI or full test suite. Use `scripts/check-fast.sh` for changed-file checks (invocation in [hosts/README.md](hosts/README.md)); parse changed Nix files and evaluate the intended host when appropriate. A successful `nixos-rebuild switch` is the full system check.
- For `currolaptop`/WSL, `modules-dev/`, work SSH, or its corporate CA/networking tasks, load the [`currolaptop` skill](.opencode/skills/currolaptop/SKILL.md). For the standalone Java dev shell, load the [`java21-dev-env` skill](.opencode/skills/java21-dev-env/SKILL.md).
- Native shared settings in `modules/common-configuration.nix` reach `mininas` through `modules/server.nix` and `minipc-n150` through `modules/desktop.nix`, but not `currolaptop`. Read the actual import chain for other modules.
- For agenix secret changes, load the [`secrets` skill](.opencode/skills/secrets/SKILL.md). Never commit plaintext secrets or private keys.

---
name: Currolaptop
description: Work on the currolaptop NixOS-WSL host, its Home Manager config, modules-dev/, work SSH, corporate certificates, GitLab or Harbor access. Load for currolaptop-specific configuration or deployment.
---

# Currolaptop (WSL development host)

Follow repo root `AGENTS.md`: run `hostname` and confirm the target before
host-specific evaluation, building, testing, or applying. `hosts/README.md`
documents the fast check command. To apply on the matching host, use `nrs`
(defined in `modules-dev/home.nix` and `modules/common-home.nix`), or:

```bash
sudo nixos-rebuild switch --flake ~/workspaces/nixos-config#currolaptop
```

For first bootstrap behind the corporate proxy, add
`--option ssl-cert-file /etc/ssl/proxy-certs/CARaiz.pem`. For lightweight
validation, parse changed Nix files with `nix-instantiate --parse` and
evaluate the intended flake attribute with `nix eval`. The full system
check is a successful `nixos-rebuild switch`.

## Imports and data flow

- `flake.nix`'s `mkHost` sets `system = "x86_64-linux"` and loads the
  NixOS-WSL module only for `isWsl = true`. It supplies `pkgsUnstable`
  via `specialArgs`.
- `hosts/currolaptop/configuration.nix` imports
  `modules-dev/configuration.nix`, `modules/openspec.nix`, and
  `modules/wsl.nix`. `modules-dev/configuration.nix` imports
  `modules/docker.nix`.
- `hosts/currolaptop/user.nix` is a plain attrset, **not** a NixOS module.
  `hosts/currolaptop/home.nix` imports it as `users`, passes it to
  `modules-dev/home.nix` as `envFilePath`, and also imports
  `modules/nvim/neovim.nix` and common/desktop SSH blocks.
  `modules-dev/home.nix` imports the user data as `envs` and imports
  `modules-dev/home/programs/ssh/work.nix`; the work GitLab login comes
  from `gitUser`.
- Home Manager SSH uses `programs.ssh.matchBlocks` with lowercase options
  (`hostname`, `user`, `identityFile`, `identitiesOnly`), not
  `programs.ssh.settings` in the pinned release.
- WSL lacks host SSH keys; `currolaptop` uses
  `/home/cacu/.ssh/id_github` as its agenix decryption identity.
  Load the `secrets` skill for secret work.

## Corporate environment and Home Manager

- `modules-dev/cacerts/CARaiz.pem` is the corporate root CA; **do not
  remove it**. `modules-dev/home.nix` fetches the private `metodologia`
  GitLab repo with `pkgs.fetchgit` and a pinned SHA. Builds require SSH
  access to `gitlab.central.sepg.minhac.age`; update `rev` and `sha256`
  together.
- Harbor Docker pulls need daemon trust as well as the system CA bundle.
  `modules-dev/configuration.nix` installs `CARaiz` and the `Comunica2`
  intermediate into `security.pki.certificateFiles` and writes their
  combined bundle to
  `/etc/docker/certs.d/harbor.dockersl.central.sepg.minhac.age/ca.crt`.
- First Home Manager activation generates an age key at
  `~/.config/sops/age/keys.txt`; add its public key to `.sops.yaml` in
  other repos using SOPS. `flake.nix` sets
  `home-manager.backupFileExtension = "backup"` globally; conflicting
  unmanaged files become `<file>.backup`.
- `currolaptop` adds `uv` and `~/.local/bin` for GitHub Spec Kit helpers.

The Java/Maven/IntelliJ shell has its **own** flake under `dev-envs/java21/`;
load the `java21-dev-env` skill for changes to that shell rather than
assuming its inputs are the system flake's inputs.

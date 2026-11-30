---
name: Java 21 Dev Env
description: Change or use the standalone dev-envs/java21 flake, including JDK/Maven/IntelliJ pins, corporate Java truststore, or JetBrains Gateway WSL setup.
---

# Java 21 dev shell

`dev-envs/java21/flake.nix` and its `flake.lock` are separate from the
root NixOS flake. Consult the current files for pins rather than assuming
they follow the root lock. Enter the shell with:

```bash
cd dev-envs/java21
nix develop
```

The `idea-java21` alias is an alternative. The shell includes a JDK 21
from its unstable input, Maven 3.9.8 from a separately pinned nixpkgs
commit, IntelliJ IDEA from unstable, and Node.js. The JDK derivation
adds corporate `CARaiz`, `ACCOMP`, and FNMT root certificates to the Java
truststore independently of the system CA setup. Do not remove these
certificate imports while changing the JDK.

The shell hook creates stable symlinks at `~/.jdks/java21-pinned`,
`~/.m2/maven-pinned`, and
`~/.local/share/jetbrains/idea-pinned` for IntelliJ/Gateway, and exports
`JAVA_HOME`, `M2_HOME`, and `IDEA_HOME`. For WSL remote development,
run `idea-gateway-bootstrap` once, then open the distro via Windows
JetBrains Gateway. See the shell hook for the current IDE setup steps.

For changed Nix files, use `nix-instantiate --parse` before evaluating the
dev shell. Do not rebuild the NixOS host solely to validate this standalone
flake. `dev-envs/whisper` uses `shell.nix`, not a flake.

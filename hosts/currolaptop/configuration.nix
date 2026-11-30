{ config, lib, pkgs, pkgsUnstable, nixos-wsl, inputs, ... }:

let
  envs = import ./user.nix;
in

{
  imports = [
    (import ../../modules-dev/configuration.nix { 
      inherit config lib pkgs;
      envFilePath = ./user.nix; 
    })
    ../../modules/openspec.nix
    (import ../../modules/wsl.nix { 
      inherit config pkgs;
      mainUser = envs.mainUser; 
    })
  ];

  system.build.nativeUtils = lib.mkForce (
    pkgsUnstable.callPackage "${nixos-wsl}/utils" {}
  );

  environment.sessionVariables.REQUESTS_CA_BUNDLE = "/etc/ssl/certs/ca-bundle.crt";

  # NixOS host SSH keys are the agenix decryption identities.
  services.openssh.enable = true;

  # WSL has no host SSH keys; use the key that matches the agenix recipient.
  age.identityPaths = lib.mkForce [ "/home/cacu/.ssh/id_github" ];

  environment.systemPackages = with pkgs; [
    (import scripts/keepass-sync.nix { inherit pkgs; })
    #https://mynixos.com/nixpkgs/package/
    vscode
    jetbrains.idea-ultimate #/ jetbrains.idea-community
    #node.js
    #python
    #wireshark
    #gh  # GitHub CLI
    #SoapUI
    # firmas
    #asn1js
    #foxe
    #xca
    # dbs
    #dbeaver
    #DbVisualizer
    #HeidiSQL
    # decompilers
    #jadx
    #jd
    firefox
    nil          # Nix LSP server for code analysis
    nixpkgs-fmt  # Nix Formatter (alternative is alejandra)
    #arduino
    #nomacs # image viewer 
    #obsidian
    # wrapper with specific JVM options example
    #(writeShellScriptBin "idea" ''
    #  exec ${jetbrains.idea-ultimate}/bin/idea-ultimate \
    #    -Dsun.java2d.xrender=false \
    #    -Dsun.java2d.opengl=false \
    #    -Dawt.useSystemAAFontSettings=lcd \
    #    "$@"
    #'')
    gocatcli
    clipse # clipboard manager https://github.com/savedra1/clipse
    python314
    (if pkgsUnstable.opencode.version == "2.2.5" then
      pkgsUnstable.opencode.overrideAttrs (_: previousAttrs: {
        node_modules = previousAttrs.node_modules.overrideAttrs {
          outputHash = "sha256-prx9dX7kUvs/E3zopkaPk5LXh3xJAy5sZeum/W8L7cA=";
        };
      })
    else pkgsUnstable.opencode)
    pkgsUnstable.mcp-nixos
    ripgrep # para que opencode lea .gitignore
    unzip
    pkgsUnstable.codex
    uv # para github spec kit, ver alternativa https://nixos.freundcloud.com/tooling/Github-spec-kit/
  ];
  #system.activationScripts.make-jdk-dir = "mkdir -p /usr/lib/jvm/default-jdk";
  #fileSystems."/usr/lib/jvm/default-jdk" = {
  #  device = "${pkgs.jdk}/lib/openjdk";
  #  options = [ "bind" ];
  #};  
  
  systemd.tmpfiles.rules = [
    "L+ /workspaces - - - - ${config.users.users.${envs.mainUser}.home}/workspaces"
    "L+ /workspaces-java - - - - /workspaces/nixos-config/dev-envs/java21/workspaces-java/"
    "L+ /repos - - - - ${config.users.users.${envs.mainUser}.home}/workspaces/nixos-config/dev-envs/java21/workspaces-java"
  ];

  # Clipse clipboard manager listener service
  systemd.user.services.clipse-listener = {
    description = "Clipse clipboard manager listener";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.clipse}/bin/clipse --listen";
      Restart = "on-failure";
      RestartSec = "5s";
    };
  };
}

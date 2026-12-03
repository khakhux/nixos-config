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

  # Disable automatic Windows drive mounts and Windows executable interop.
  # These restrictions apply to every user in this WSL distro.
  wsl.wslConf = {
    automount.enabled = false;
    interop = {
      enabled = false;
      appendWindowsPath = false;
    };
  };
  wsl.interop.includePath = false;

  # Override NixOS-WSL's passwordless sudo default.
  security.sudo.wheelNeedsPassword = true;

  # Local OpenCode account; use a separate group for shared projects.
  users.groups.ai-agent = { };
  users.groups.agent-projects.members = [ envs.mainUser "ai-agent" ];
  users.users.ai-agent = {
    isNormalUser = true;
    description = "OpenCode agent";
    group = "ai-agent";
    homeMode = "0700";
    packages = [ pkgs.git ];
  };

  system.build.nativeUtils = lib.mkForce (
    pkgsUnstable.callPackage "${nixos-wsl}/utils" {}
  );

  environment.sessionVariables.REQUESTS_CA_BUNDLE = "/etc/ssl/certs/ca-bundle.crt";

  # Windows Orca connects to localhost:2222 through WSL localhost forwarding.
  # Keep SSH local to this laptop and separate from Windows OpenSSH on port 22.
  services.openssh = {
    enable = false;
    ports = [ 2222 ];
    listenAddresses = [ { addr = "127.0.0.1"; } ];
    openFirewall = false;
    settings = {
      AllowUsers = [ envs.mainUser ];
      PermitRootLogin = "no";
      PubkeyAuthentication = true;
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      # Required by Orca's managed SSH server connection.
      AllowTcpForwarding = true;
      X11Forwarding = false;
    };
  };

  # Dedicated Windows Orca public key for key-only SSH access.
  # Never copy its private key into WSL or this repository.
  users.users.${envs.mainUser}.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPYc9zhyLY/3whcEd1dr9tnpHxu0pgPa90xMewmx0t3R orca-windows"
  ];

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
    "L+ /workspaces-java - - - - /workspaces/nixos-config/dev-envs/java21/workspaces-java/"
    "L+ /repos - - - - /workspaces/nixos-config/dev-envs/java21/workspaces-java"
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

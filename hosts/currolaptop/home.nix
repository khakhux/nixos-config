{ config, pkgs, ... }:

let
  users = import ./user.nix;
in
{
  imports = [
    (import ../../modules-dev/home.nix { 
      inherit config pkgs;
      envFilePath = ./user.nix; 
    })
    (import ../../modules/nvim/neovim.nix { 
      inherit config pkgs;
    })
    (import ../../modules/home/programs/ssh/common.nix {})
    (import ../../modules/home/programs/ssh/desktop.nix { inherit users; })
  ];

  home.file.".ssh/known_hosts_nix".source = ./known_hosts;

  xdg.configFile =
    let
      linkJsonFiles =
        targetSubdir: srcDir:
        pkgs.lib.pipe (builtins.readDir srcDir) [
          (pkgs.lib.filterAttrs (name: type: type == "regular" && pkgs.lib.hasSuffix ".json" name))
          (builtins.mapAttrs (
            name: _: {
              source = "${srcDir}/${name}";
            }
          ))
          (pkgs.lib.mapAttrs' (name: val: pkgs.lib.nameValuePair "${targetSubdir}/${name}" val))
        ];
    in
    (linkJsonFiles "nono/profiles" ../../nono/profiles)
    // (linkJsonFiles "nono/profile-drafts" ../../nono/profile-drafts);

  home.packages = with pkgs; [    
    mc # midnight commander, similar to norton commander
  ];

  # para github spec kit
  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  programs.bash = {
    enable = true;
    shellAliases = { 
      opencode-safe = "nono run --profile opencode-safe --allow-cwd -- opencode --standalone";
      opencode-java = "nono run --profile opencode-java-dev-wsl -- opencode --standalone";      
    };
  };
}

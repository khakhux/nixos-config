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
      opencode-safe = "nono run --profile opencode-local -- opencode --standalone";
    };
  };
}

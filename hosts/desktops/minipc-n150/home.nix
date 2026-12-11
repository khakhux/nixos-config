{ config, pkgs, ... }:

let
  users = import ../../../users.nix;
in
{
  imports = [
    ../../../modules/common-home.nix
    ../../../modules/git.nix
    (import ../../../modules/home/programs/ssh/desktop.nix { inherit users; })
    #(import ../../../modules/nvim/neovim.nix {
    #  inherit config pkgs;
    #})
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
    (linkJsonFiles "nono/profiles" ../../../nono/profiles)
    // (linkJsonFiles "nono/profile-drafts" ../../../nono/profile-drafts);

  home.packages = with pkgs; [    
    mc # midnight commander, similar to norton commander
    gnome-commander
  ];

  programs.bash = {
    enable = true;
    shellAliases = { 
      opencode-safe = "nono run --profile opencode-safe --allow-cwd -- opencode --standalone";
    };
  };
}

{l, pkgs, ...}: let
  sessions = (l.call ./sessions.nix {}).list;
in {
  imports = [
    ./greetd.nix
  ];
  
  services.displayManager.sessionPackages = sessions;
}

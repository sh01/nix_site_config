# TODO: evremap?
{pkgs, ...}: let
  inherit (builtins) toFile;
  sessRunner = toFile "wayland-sess-run" ''
#!${pkgs.bash}/bin/bash

export XDG_SESSION_TYPE=wayland
#export XDG_SESSION_DESKTOP=??
#export XDG_CURRENT_DESKTOP=??

export MOZ_ENABLE_WAYLAND=1
export QT_QPA_PLATFORM=wayland
export SDL_VIDEODRIVER=wayland
export _JAVA_AWT_VM_NONREPARENTING=1

exec "${pkgs.labwc}/bin/labwc" -s "${sess2}"
'';

  sess2 = toFile "wayland-sess-run2" ''
    ${pkgs.bemenu}/bin/bemenu
'';
in {
  environment.systemPackages = with pkgs; [wlr-randr];
  programs = {
    labwc.enable = true;
    xwayland.enable = true;
  };
  services = {
    wlock.enable = true;
  };
}

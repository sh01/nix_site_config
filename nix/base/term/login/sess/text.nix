{pkgs, ...}: let
  inherit (pkgs) writeTextDir writeShellScript;
  shellWrapper = writeShellScript "run_login.sh" ''
exec /run/current-system/sw/bin/zsh --login
'';

in {
  services.displayManager.sessionPackages = [
    ((writeTextDir "share/wayland-sessions/shell-text.desktop" ''
[Desktop Entry]
Version=1.0
Name=Shell
Exec=${shellWrapper}
Icon=
Type=Application
DesktopNames=Shell
'').overrideAttrs (_: { passthru.providedSessions = ["shell-text"]; }))
  ];
}

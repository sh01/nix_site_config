{pkgs, config, ...}: let
  inherit (pkgs) writeTextDir writeShellScript;
  inherit (pkgs.lib.attrsets) mapAttrsToList;
  shell = "/run/current-system/sw/bin/zsh --login";
  mkSess = {name, cmd}: let
    shellWrapper = writeShellScript "run_login_${name}.sh" ''
exec ${cmd}
'';
    sessDir = writeTextDir "share/wayland-sessions/${name}.desktop" ''
[Desktop Entry]
Version=1.0
Name=${name}
Exec=${shellWrapper}
Icon=
Type=Application
DesktopNames=Shell
'';
    out = sessDir.overrideAttrs (_: { passthru.providedSessions = [name]; });
  in out;
  mkSess2 = name: v: mkSess {inherit name; inherit (v) cmd;};
  
  impSess = x: (import x {inherit pkgs config shell;});
  sessionArgs = {
    "shell-text".cmd = shell;
  };
  sessionList = mapAttrsToList mkSess2 sessionArgs;
in {
    list = sessionList;
}

# DEPRECATED-EXPERIMENTAL:
# Kmscon as of 2026 turns out to not be suitable for this, failing to start
# unprivileged and having no option to self-terminate on shell exit.
# This code is left as documentation.
{pkgs, config, shell, ...}: let
  inherit (config.services.xserver) xkb;
  confF = pkgs.writeText "kmscon.conf" ''
xkb-model ${xkb.model}
xkb-layout ${xkb.layout}
xkb-options ${xkb.options}
xkb-variant ${xkb.variant}
no-switchvt
sb-size 10000
login ${shell}
'';
in {
  "shell-kmscon" = {
    cmd = ''${pkgs.kmscon}/bin/kmscon --config ${confF} --login -- ${shell}'';
  };
}


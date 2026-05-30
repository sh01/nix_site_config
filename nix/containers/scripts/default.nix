{pkgs, l, ...}: let
  inherit (pkgs) writeShellApplication replaceVars;
  inherit (l.lib) subScript subInts;
  inherit (pkgs.xorg) xauth;

  fPatchXauth = replaceVars ./patch_xauth.py subInts.py;
  fSetupAuth = replaceVars ./setup_cont_auth.sh {
    src = ./setup_cont_auth.sh;
    xauth = "${pkgs.xorg.xauth}/bin/xauth";
    inherit fPatchXauth;
  };
  
in {
  inherit fSetupAuth;
}

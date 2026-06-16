{pkgs, l, ...}: let
  inherit (pkgs) writeShellApplication replaceVarsWith;
  inherit (l.lib) subScript subInts;
  inherit (pkgs.xorg) xauth;

  fPatchXauth = replaceVarsWith {
    src = ./patch_xauth.py;
    replacements = subInts.py;
    isExecutable = true;
  };
  
  fSetupAuth = replaceVarsWith {
    src = ./setup_cont_auth.sh;
    replacements = {
      xauth = "${pkgs.xorg.xauth}/bin/xauth";
      inherit fPatchXauth;
    } // subInts.bash;
    isExecutable = true;
  };
in {
  inherit fSetupAuth;
}

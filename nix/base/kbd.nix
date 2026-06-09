{lib, ...}: let
  inherit (lib) concatStringsSep;
in {
  console.useXkbConfig = true;
  services.kmscon.useXkbConfig = true;
  services.xserver.xkb = {
    layout = "us";
    model = "pc104";
    options = concatStringsSep "," [
      "terminate:ctrl_alt_bksp"
      "caps:hyper"
    ];
  };
}

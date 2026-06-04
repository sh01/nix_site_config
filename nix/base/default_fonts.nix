{pkgs,...}: let
  inherit (pkgs.lib) mkForce;
in rec {
  fonts = {
    enableDefaultPackages = true;
    fontDir.enable = true;
    fontconfig = {
      defaultFonts.serif = mkForce ["DejaVu Sans"];
      hinting.enable = false;
      subpixel.lcdfilter = "none";
    };
    packages = with pkgs; [
      dejavu_fonts
      unifont
      unifont_upper
    ];
  };
}

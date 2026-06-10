{pkgs,...}: let
  inherit (pkgs.lib) mkForce;
  dfSans = ["DejaVu Sans"];
  dfMono = ["DejaVuSansM Nerd Font Mono"];
in rec {
  fonts = {
    enableDefaultPackages = true;
    fontDir.enable = true;
    fontconfig = {
      defaultFonts = {
        serif = mkForce dfSans;
        sansSerif = mkForce dfSans;
        monospace = mkForce dfMono;
      };
      hinting.enable = false;
      subpixel.lcdfilter = "none";
    };
    packages = (with pkgs.nerd-fonts; [
      dejavu-sans-mono
      bitstream-vera-sans-mono
      comic-shanns-mono
      commit-mono
      droid-sans-mono
    ]) ++ (with pkgs; [
      dejavu_fonts
      unifont
      unifont_upper
    ]);
  };
}

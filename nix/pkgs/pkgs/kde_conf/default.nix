{pkgs, stdenv, ...}: pkgs.srcOnly {
  inherit stdenv;
  name = "SH_kde_conf";
  src = ./c;
} // {
  meta = {
    priority = "-9";
  };
}

{pkgs, ...}: let
  inherit (pkgs.lib) mkDefault;
  tNight = 3500;
  rsConf = pkgs.writeText "redshift.conf" ''
[redshift]
dawn-time=10:10
dusk-time=23:59
fade=0
adjustment-method=randr
'';
in {
  location = {
    provider = "manual";
    # Not relevant, but nixos config insists on it
    latitude = mkDefault 0.0;
    longitude = mkDefault 0.0;
  };
  services.redshift = {
    enable = true;
    temperature.night = "${tNight}";
    extraOptions = ["-c" "${rsConf}"];
  };
}

# Libinput variant limited to keyboards by default.
# Attempt to play nice with synaptics.
{lib, pkgs, ...}: let
  inherit (lib) mkForce;
  liMod = pkgs.xorg.xf86inputlibinput;
in {
  services.libinput.enable = mkForce false;
  services.xserver.modules = [liMod];
  environment.systemPackages = [liMod];
  services.xserver.inputClassSections = [''
        Identifier "libinput keyboard catchall"
        MatchIsKeyboard "on"
        MatchDevicePath "/dev/input/event*"
        Driver "libinput"
''];
  services.udev.packages = [ pkgs.libinput.out];
}

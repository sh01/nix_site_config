{pkgs, l,  ...}: {
  ### System profile packages
  environment.systemPackages = with (pkgs.callPackage ../../pkgs/pkgs/meta {}); [
    sys_terminal
  ];
  services.earlyoom.enableNotifications = true;
  imports = [
    (l.call ./base.nix)
  ];
}

# Higurashi is a NixOS-based rescue system-on-a-usb-drive.
# This is its top-level configuration file.

{ config, pkgs, lib, l, ... }:

let
  inherit (lib) mkForce;
in {
  imports = with l.conf; [
    default
    site
    ../../fix
    ./hardware-configuration.nix
    (l.call ../../base/term)
    (l.call ../../base/std_boot2.nix {structuredExtraConfig=(l.call ./kernel_conf.nix {});})
  ];

  ##### Host id stuff
  networking = {
    usePredictableInterfaceNames = false;
  };
  
  # Name network devices statically based on MAC address
  services.udev.extraRules = ''
    SUBSYSTEM=="net", ACTION=="add", ATTR{address}=="14:da:e9:92:4a:ae", KERNEL=="eth*", NAME="eth_lan"
    SUBSYSTEM=="net", ACTION=="add", ATTR{address}=="74:d0:2b:2b:7c:7f", KERNEL=="eth*", NAME="eth_lan"
    SUBSYSTEM=="net", ACTION=="add", ATTR{address}=="54:ee:75:04:0e:ae", KERNEL=="eth*", NAME="eth_lan"
  '';

  ### System profile packages
  environment.systemPackages = with (pkgs.callPackage ../../pkgs/pkgs/meta {}); [
    cliStd
    cliDbg
    nixBld
    cliMisc
    
    wifi
  ];

  hardware.alsa.enable = false;
  security.polkit.enable = mkForce false;

  fileSystems = let
  in {
    "/" = { options=["noatime" "nodiratime"]; };
  };

  ### Disable GRUB
  boot = {
    initrd.luks = {
      mitigateDMAAttacks = true;
      devices = mkForce {};
    };
    #loader.grub.enable = false;  # We're using start_nix.
  };

  ### Networking
  networking.dhcpcd.allowInterfaces = [];
  system.includeBuildDependencies = mkForce false;

  services.getty.helpLine = "\nLog in as \"root\" or \"sh\" with an empty password.";
}

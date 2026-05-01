# Jibril is a desktop deployment with a focus on games.
{ config, pkgs, lib, l, ... }:

let
  inherit (lib) mkForce mkMerge;
  ssh_pub = (import ../../base/ssh_pub.nix);
in rec {
  imports = with l.conf; [
    default
    site
    ../../fix
    (l.call ./hardware-configuration.nix)
    ../../base/hw/intel
    (l.call ../../base/term/desktop.nix)
    (l.call ../../base/std_efi_boot.nix {structuredExtraConfig=(l.call ./kernel_conf.nix {});})
    (l.call ../../base/term/gaming_box.nix)
    ((l.call ../../containers {}).termC ssh_pub.jibril)
    ../../base/term/game_pads.nix
  ] ++ [l.srv.wireguard];
  
  ### Boot config
  nix.settings.max-jobs = 3;
  nix.settings.cores = 8;
  boot.initrd.luks.devices."root" = {
    device = "/dev/mapper/jibril_vg0-root";
    preLVM = mkForce false;
  };
  
  ### Networking
  networking = l.netHostInfo // {
    useNetworkd = true;
    interfaces."eth_lan" = {
      useDHCP = true;
    };
  };
  systemd.network = l.netX "eth_lan" // {
    networks."x" = {
      address = [];
      routes = [];
      DHCP = "yes";
    };
  };
  
  services.udev.extraRules = (builtins.readFile ./udev.rules);
  # powerManagement.cpuFreqGovernor = "powersave";

  fileSystems = {
    "/" = {
      label = mkForce null;
      device = "/dev/mapper/root";
      fsType = "btrfs";
      options = ["noatime" "nodiratime" "space_cache" "autodefrag"];
    };
    "/boot" = { device = "/dev/disk/by-partlabel/jibril_EFI_sys"; options=["noauto" "noatime" "nodiratime"];};
  };

  ### Services
  services.dnsmasq.settings.server = mkForce ["10.17.2.1"];
  services.openssh.moduliFile = ./sshd_moduli;

  ### User / Group config
  # Define paired user/group accounts.
  users = mkMerge [
    (l.lib.mkUserGroups (with l.vars.userSpecs {}; default ++ [sophia ilzo]))
    { users.stash.openssh.authorizedKeys.keys = [ssh_pub.zeno.alyssa ssh_pub.aoko.alyssa];}
  ];

  # The NixOS release to be compatible with for stateful data such as databases.
  system.stateVersion = "21.11";
}

# Keiko is a storage system.
{ config, pkgs, lib, l, ... }:

let
  inherit (lib) mkForce;
  ssh_pub = import ../../base/ssh_pub.nix;
in {
  imports = with l.conf; [
    default
    site
    (l.call ./hardware-configuration.nix {})
    ../../base/nox.nix
    ../../fix/19_9.nix
    ../../base/hw/intel
    l.ntpClient
    (l.call ../../base/std_efi_boot.nix {structuredExtraConfig = (l.call ./kernel_conf.nix {});})
  ] ++ [l.srv.wireguard];

  #environment.etc."nix/nix.conf".source = mkForce (builtins.readFile ../../base/nix.conf);
  ##### Host id stuff
  networking = l.netHostInfo // {
    iproute2 = l.vars.iproute2;
    interfaces = {
      "eth_lan" = {
        ipv4.addresses = [
          {address = "10.17.1.11"; prefixLength = 24;}
        ];
        ipv4.routes = [
          {address = "0.0.0.0"; prefixLength = 0; via = "10.17.1.1";}
        ];
        ipv6.addresses = [
          #{ address = "2001:470:7af3:1:1::2"; prefixLength = 80;}
          { address = "fd9d:1852:3555:0200:ff01::2"; prefixLength = 56;}
        ];
        ipv6.routes = [
          #{ address = "fd9d:1852:3555::"; prefixLength = 48; via = "fd9d:1852:3555:200::1";}
        ];
      tempAddress = "disabled";
      };
    };
    firewall.enable = false;
    resolvconf.extraConfig = "resolv_conf=/etc/__resolvconf.out";
    useNetworkd = true;

    nftables = {
      enable = true;
      rulesetFile = ./nft.conf;
    };
  };

  # Name network devices statically based on MAC address
  services.udev.extraRules = ''
    SUBSYSTEM=="net", ACTION=="add", ATTR{address}=="14:da:e9:92:4a:ae", KERNEL=="eth*", NAME="eth_lan"
    SUBSYSTEM=="net", ACTION=="add", ATTR{address}=="00:1e:67:df:b2:64", KERNEL=="eth*", NAME="eth_lan"
    SUBSYSTEM=="net", ACTION=="add", ATTR{address}=="40:8d:5c:cd:ec:59", KERNEL=="eth*", NAME="eth_lan"
    SUBSYSTEM=="net", ACTION=="add", ATTR{address}=="74:56:3c:9c:15:66", KERNEL=="eth*", NAME="eth_lan"
  '';

  ### System profile packages
  environment.systemPackages = with pkgs; with (l.call ../../pkgs/pkgs/meta {}); [
    base
    cliStd
    nixBld
    uptimed
  ];

  systemd = {
    services = {
      # Hack around nix issues with bringing up eth_lan in this config
      "SH_force_eth" = {
        wantedBy = ["multi-user.target"];
        wants = ["network-addresses-eth_lan.service"];
        startLimitIntervalSec = 8;
        serviceConfig = {
          Restart = "on-failure";
          RemainAfterExit = "yes";
        };
        path = with pkgs; [coreutils iproute2];
        script = ''
ip addr show eth_lan up
test -n "$(ip addr show eth_lan up)"
'';
      };
      "SH_disks" = rec {
        #wantedBy = ["multi-user.target"];
        wants = ["multipathd.service"];
        after = wants;
        startLimitIntervalSec = 8;
        serviceConfig = {
          Restart = "no";
          RemainAfterExit = "yes";
        };
        path = with pkgs; [coreutils multipath-tools lvm2];
        script = ''
# dep multipathd.service
for p in /dev/disk/by-id/dm-name-3500*; do
    kpartx -a -v "$p"
done

sleep 1
vgchange -ay a7
test -e /dev/mapper/a7-main
'';
      };
    };
  };
  
  security.polkit.enable = false;

  environment.etc."resolv.conf" = l.dns.resolvConf;

  fileSystems = let
    baseOpts = ["noatime" "nodiratime"];
    btrfsOpts = baseOpts ++ ["autodefrag" "space_cache=v2"];
    btrfsOptsNA = btrfsOpts ++  ["noauto"];
  in {
    "/" = { device = "/dev/mapper/root"; options=btrfsOpts; };
    "/boot" = { device = "/dev/disk/by-partlabel/EFI_sys"; options=["noauto"] ++ baseOpts; };
    #"/mnt/a0" = { device = "/dev/mapper/a0"; options = btrfsOptsNA; };
    #"/mnt/a1" = { device = "/dev/mapper/a1"; options = btrfsOptsNA; };
    "/mnt/a7" = { device = "/dev/mapper/a7"; options = btrfsOptsNA; };
  };

  services.multipath = let
    no = "no";
  in {
    enable = true;
    pathGroups = [];
    defaults = ''
      skip_kpartx no
      path_grouping_policy multibus
      find_multipaths yes
'';
  };
  
  ### Boot config
  # boot.loader.initScript.enable = true;
  hardware.cpu.intel.updateMicrocode = true;
  boot = {
    initrd = {
      luks.devices = {
        "root" = {
          device = "/dev/disk/by-partlabel/keiko_root";
          #preLVM = true;
          #keyFile = "/dev/disk/by-partlabel/keiko_key1";
          #keyFileSize = 64;
        };
      };
      preFailCommands = ''${pkgs.bash}/bin/bash'';
      supportedFilesystems = ["btrfs"];
    };
    supportedFilesystems = ["btrfs"];
    loader.grub = {
      enable = true;
      #device = "/dev/disk/by-id/usb-SanDisk_Cruzer_Blade_4C532000070826116035-0:0";
      #device = "/dev/disk/by-id/ata-WDC_WD60EFRX-68L0BN1_WD-WX11DB56ZPT9";
      memtest86.enable = true;
      splashImage = null;
    };
  };
  
  ### Networking

  ### Services
  services.openssh.moduliFile = ./sshd_moduli;
  services.uptimed.enable = true;

  ### User / Group config
  # Define paired user/group accounts.
  # {keys={"sh"=[];};}
  users = (l.lib.mkUserGroups (with l.vars.userSpecs {keys={"sh"=[ssh_pub.kokoro.sh ssh_pub.kokoro.root];};}; default ++ [
    sh cc es_github mail-sh
    #sh_yalda
    sh_kokoro
  ]));

  # The NixOS release to be compatible with for stateful data such as databases.
  system.stateVersion = "16.09";
}

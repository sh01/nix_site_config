# Kokoro is a laptop terminal deployment.
{ config, pkgs, lib, l, ... }:

let
  inherit (lib) mkForce mkMerge;
  ssh_pub = (import ../../base/ssh_pub.nix);
  cont = (l.call ../../containers {});
in rec {
  imports = with l.conf; [
    default
    site
    ../../fix
    ../../base/hw/intel
    (l.call ../../base/term/desktop.nix)
    (l.call ../../base/std_efi_boot.nix {structuredExtraConfig=(l.call ./kernel_conf.nix {});})
    #(l.call ../../base/term/gaming_box.nix)
    (cont.termCBrowsers ssh_pub.kokoro)
    (l.call ../../base/libinput_kb.nix)
  ] ++ [l.srv.wireguard];
  
  ### Boot config
  nix.settings.max-jobs = 3;
  nix.settings.cores = 8;

  boot.initrd = {
    luks.devices = {
      "root" = {
        device = "/dev/disk/by-partlabel/kokoro_root_c";
        preLVM = true;
        fallbackToPassword = true;
        allowDiscards = true;
      };
    };
    preFailCommands = ''${pkgs.bash}/bin/bash'';
    supportedFilesystems = ["btrfs"];
  };
  
  ### Networking
  networking = l.netHostInfo // {
    useNetworkd = true;
    nftables = {
      enable = true;
      ruleset = (l.call ./nft.nix {inPortStr=","; wgInPortStr="22";});
    };
  
  };
  systemd = {
    network = l.netX "eth_lan" // {
    #networks."x" = {
      #address = [];
      #routes = [];
      #DHCP = "yes";
    #};
    };
  } // cont.termS;

  services.pulseaudio.enable = mkForce false;
  #hardware.trackpoint = {
  #  enable = true;
  #  device = "SYNA800E:00 06CB:CE67 Mouse";
  #};

  services.xserver = {
    synaptics = {
      enable = true;
    };
  };
  
  services.udev.extraRules = (builtins.readFile ./udev.rules);
  # powerManagement.cpuFreqGovernor = "powersave";

  fileSystems = {
    "/" = {
      label = mkForce null;
      device = "/dev/mapper/root";
      fsType = "btrfs";
      options = ["noatime" "nodiratime" "space_cache=v2"];
    };
    "/boot" = { device = "/dev/disk/by-partlabel/kokoro_EFI_sys"; options=["noauto" "noatime" "nodiratime"];};
  };

  ### Services
  #services.dnsmasq.settings.server = mkForce ["10.17.2.1"];
  services.openssh.moduliFile = ./sshd_moduli;
  services.gvfs.enable = mkForce false;

  ### User / Group config
  # Define paired user/group accounts.
  users = mkMerge [
    (l.lib.mkUserGroups (with l.vars.userSpecs {}; default ++ []))
  ];

  # The NixOS release to be compatible with for stateful data such as databases.
  system.stateVersion = "24.11";
}

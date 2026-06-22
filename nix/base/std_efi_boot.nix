{config, pkgs, lib, structuredExtraConfig, ...}: let
  inherit (lib) mkForce mkDefault;
  fsS = {
    btrfs = true;
    zfs = mkForce false;
  };
in {
  imports = [
    (import ./std_boot2.nix {inherit pkgs structuredExtraConfig;})
  ];
  
  boot = {
    initrd = {
      luks.devices = {
        "root" = {
          preLVM = true;
          fallbackToPassword = true;
          allowDiscards = true;
          keyFileSize = pkgs.lib.mkDefault 64;
        };
      };
      supportedFilesystems = fsS;
    };
    supportedFilesystems = fsS;
    
    loader.efi = {
      canTouchEfiVariables = mkDefault false;
      efiSysMountPoint = "/boot";
    };
    
    loader.grub = {
      enable = true;
      copyKernels = true;
      device = "nodev";
      memtest86.enable = true;
      splashImage = null;
      
      efiSupport = true;
      efiInstallAsRemovable = !config.boot.loader.efi.canTouchEfiVariables;
    };
  };
  
  fileSystems."/" = {
    #label = "root";
    fsType = "btrfs";
    options = ["noatime" "nodiratime" "ssd" "discard"];
  };
}

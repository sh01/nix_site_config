{pkgs, lib, structuredExtraConfig, ...}: {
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
    };
    
    loader.efi = {
      #canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
    
    loader.grub = {
      enable = true;
      copyKernels = true;
      device = "nodev";
      # memtest86.enable = true;
      splashImage = null;
      
      efiSupport = true;
      efiInstallAsRemovable = true;
    };
  };
  
  fileSystems."/" = {
    #label = "root";
    fsType = "btrfs";
    options = ["noatime" "nodiratime" "ssd" "discard"];
  };
}

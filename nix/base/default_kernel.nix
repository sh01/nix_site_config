{pkgs, structuredExtraConfig ? {}, ...}@args: let
  inherit (pkgs) callPackage buildPackages ncurses fetchurl stdenv perl buildLinux hostPlatform;

  features = {
    iwlwifi = false;
    efiBootStub = true;
    needsCifsUtils = false;
    netfilterRPFilter = true;
  };
  
  cKernel = (buildLinux (rec {
    version = "6.14.5";
    src = fetchurl {
      url = "mirror://kernel/linux/kernel/v6.x/linux-${version}.tar.xz";
      hash = "sha256-KCB+xSu+qjUHAQrv+UT0QvfZ8isoa3nK9F7G3xsk9Ak=";
    };

    inherit buildPackages callPackage ncurses stdenv perl buildLinux hostPlatform structuredExtraConfig;
    kernelPatches = [];
  } // features));
  nKernel = pkgs.linuxKernel.kernels.linux_6_6.override (args // {inherit features;});
  cFirmware = pkgs.overrideAttrs (_: prev: prev // {
    version = "20260110";
    src = prev.src // {
      hash = "sha256-SOBRZttTn07o0prJ0japRELFsbGhYKlm9v5rQr1xQzE=";
    };
  });
    
in cKernel

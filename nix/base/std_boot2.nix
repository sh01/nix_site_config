# Boot settings agnostic to partition and loader
{pkgs, structuredExtraConfig, ...}: {
  boot = {
    kernelPackages = pkgs.linuxPackagesFor (pkgs.callPackage ./default_kernel.nix {inherit structuredExtraConfig;});
    blacklistedKernelModules = [
      "snd" "rfkill" "fjes" "8250_fintek" "eeepc_wmi" "autofs4" "psmouse"
      "firewire_ohci" "firewire_core" "firewire_sbp2"
      "wireguard"
    ];
    initrd = {
      preFailCommands = ''${pkgs.bash}/bin/bash'';
      supportedFilesystems = ["btrfs"];
    };
  };
}

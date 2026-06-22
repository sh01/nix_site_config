# Yalda is a desktop deployment with a focus on games.
{ config, pkgs, lib, l, ... }:

let
  inherit (lib.strings) concatStringsSep;
  cont = l.call ../../containers {
    emounts = {
      "/mnt/ys1/c".isReadOnly = false;
    };
    extraSrv = (l.lib.startupScriptC {name="mount_userdirs"; script=''
mountpoint -q /home/prsw/sh/vg && exit 1

BASE=/mnt/ys1/c
mountpoint -q "$BASE" || exit 1

for pa in "/home/prsw" "/home/prsw_net"; do
  for pb in "sh"; do
    for pc in "vg" ".wine/drive_c"; do
      P="$pa/$pb/$pc"
      if [ ! -e "$P" ]; then
        continue
      fi
      echo "== $P"
      mount --bind "$BASE$P" "$P"
    done
  done
done'';});
  };
  ssh_pub = (import ../../base/ssh_pub.nix).yalda;
  kconf = import ./kernel_conf.nix {inherit l lib;};
in rec {
  imports = (with l.conf; [
    default
    site
    (l.call ./hardware-configuration.nix)
    #(l.call ../../base/term/boot.nix)
    ../../base/hw/intel
    ../../base/hw/logitech_marble.nix
    (l.call ../../base/term/desktop.nix)
    (l.call ../../base/term/gaming_box.nix)
    (cont.termC ssh_pub)
    (l.call ../../base/std_efi_boot.nix {structuredExtraConfig = kconf;})
    ../../base/term/game_pads.nix
    ../../fix
  ]) ++ [l.srv.wireguard];

  # hardware: RAM constraints
  nix.settings.cores = 3;
  nix.settings.max-jobs = 2;

  boot = {
    initrd.luks.devices."root".device = "/dev/disk/by-partlabel/yalda_root";
    loader.efi.canTouchEfiVariables = true;
  };
  #boot.kernelPackages = pkgs.linuxPackagesFor (l.call ../../base/default_kernel.nix {structuredExtraConfig = kconf;});
    
  ##### Host id stuff
  networking = l.netHostInfo // {
    firewall.enable = false;
    useNetworkd = true;
  };
  
  systemd = {
    services = {
      "container@prsw".startLimitIntervalSec = 0;
      "container@prsw-net.service".startLimitIntervalSec = 0;
      SH_mount_ys = rec {
        partOf = ["multi-user.target"];
        wantedBy = ["container@prsw.service" "container@prsw-net.service" "mnt-ys1.mount"];
        before = wantedBy;
        description = "SH_mount_ys";
        unitConfig = {
          DefaultDependencies = "no";
        };
        serviceConfig = {
          Restart = "on-failure";
          RemainAfterExit = "yes";
        };
        
        path = with pkgs; [coreutils eject lvm2 kmod cryptsetup util-linux];
        script = ''
mountpoint -q /mnt/ys1 && exit 0
# Set up /mnt/ys1
dmsetup mknodes
modprobe bcache

sleep 1
# aka /dev/disk/by-uuid/79c5f4e4-95a0-4bde-b623-c6a5a0c64b17
bdev="$(basename $(readlink /sys/fs/bcache/bf9dc10c-1c84-4a16-928e-d1019a4b30b9/bdev0/dev))"
test -e /dev/mapper/ys1 || cryptsetup luksOpen --key-file=/var/crypt/ys1 "/dev/$bdev" ys1
#for disk in /dev/mapper/ys1 /dev/mapper/root_base0p2; {
  # Already registered disks will throw errors; ignore those
#  echo $disk > /sys/fs/bcache/register || true
#}
sleep 2 # wait for kernel to link disk label
'';
      };
    };
    enableEmergencyMode = false;
    network = l.netX "eth_lan";
  };

  services.udev = {
    extraRules = ''
      # Name network devices statically based on MAC address
      SUBSYSTEM=="net", ACTION=="add", ATTR{address}=="04:d4:c4:57:f9:da", KERNEL=="eth*", NAME="eth_lan"
      # 2023-10-28 B760M DS3H AX
      SUBSYSTEM=="net", ACTION=="add", ATTR{address}=="74:56:3c:46:b8:19", KERNEL=="eth*", NAME="eth_lan"
      # 2026-06-19 B860M DS3H
      SUBSYSTEM=="net", ACTION=="add", ATTR{address}=="10:ff:e0:b3:28:c3", KERNEL=="eth*", NAME="eth_lan"

      # AMDGPU i2c DDC device
      SUBSYSTEM=="i2c-dev", ACTION=="add", ATTR{name}=="AMDGPU DM aux hw bus 2", MODE="0660", GROUP="video"
    '';
  };

  fileSystems = let
    baseOpts = ["noatime" "nodiratime"];
    btrfsOpts = baseOpts ++ ["space_cache=v2" "autodefrag" "discard=async"];
  in {
    "/" = { device = "/dev/mapper/yalda_r0-root"; options=btrfsOpts;};
    "/boot" = { device = "/dev/disk/by-partlabel/yalda_ESP_0"; options=baseOpts;};
    "/mnt/ys1" = { device = "/dev/mapper/ys1"; options=btrfsOpts ++ ["noauto" "nossd"]; };
  };
  
  services.openssh.moduliFile = ./sshd_moduli;
  # The NixOS release to be compatible with for stateful data such as databases.
  system.stateVersion = "21.11";
}

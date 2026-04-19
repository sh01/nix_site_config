{lib, l, ...}:
let
  inherit (lib) mkForce;
  vars = import ../../base/vars.nix {inherit l lib;};
  ko = vars.kernelOpts;
in with ko; with (l.i_nixpkgs "lib/kernel.nix" {lib = null;}); base // netStd // termHwStd // termVideo // hwAudio // blkStd // usbStd // devFreq // x86Std // {
IRQ_TIME_ACCOUNTING = yes;
MODULE_FORCE_LOAD = yes;
}

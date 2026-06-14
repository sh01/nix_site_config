{lib, l, ...}:
let
  vars = (import ../../base/vars.nix {inherit l lib;});
  ko = vars.kernelOpts;
in with ko; with (l.i_nixpkgs "lib/kernel.nix" {lib = null;}); base // netStd // termHwStd // termVideo // blkStd // usbStd // devFreq // x86Std // {
MODULE_FORCE_LOAD = yes;
}

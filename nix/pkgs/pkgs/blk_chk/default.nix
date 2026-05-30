{ pkgs, ...}:

pkgs.replaceVars ./blk_chk.py {
  name = "blk_chk";
  dir = "bin";
  isExecutable = true;
  python3 = [pkgs.python3];
}

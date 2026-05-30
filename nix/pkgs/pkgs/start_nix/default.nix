{ pkgs, ...}:

pkgs.replaceVars ./start_nix.py {
  name = "start_nix";
  dir = "bin";
  isExecutable = true;
  python3 = [pkgs.python3];
}

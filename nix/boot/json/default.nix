{l, pkgs, ...}: {
  install = pkgs.replaceVars ./builder.py {
    isExecutable = true;
    python3 = [pkgs.python3];
    out_filename = "/boot/nix.json";
  };
}

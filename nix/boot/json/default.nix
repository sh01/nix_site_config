{l, pkgs, ...}: {
  install = pkgs.replaceVarsWith {
    src = ./builder.py;
    isExecutable = true;
    replacements = {
      python3 = [pkgs.python3];
      out_filename = "/boot/nix.json";
    };
  };
}

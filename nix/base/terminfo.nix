{pkgs, ...}: {
  environment.systemPackages = map (x: x.terminfo) (with pkgs; [
    kitty
  ]);
}

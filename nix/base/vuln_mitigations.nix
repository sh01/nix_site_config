{lib, ...}: let
  inherit (lib) intersperse concatStrings;
  
  badMods = [
    # CVE-2026-31431
    "algif_aead"
    # Dirty Frag
    "esp4" "esp6" "rxrpc"
  ];

  modBlockInstall = m: "install ${m} /usr/bin/env false";
  modsBlockInstall = mods: concatStrings (intersperse "\n" (map (modBlockInstall) mods));
in {
  boot = {
    extraModprobeConfig = modsBlockInstall badMods;
    blacklistedKernelModules = badMods;
  };
}

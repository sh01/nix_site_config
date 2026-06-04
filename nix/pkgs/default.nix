{ host_system ? builtins.currentSystem, pkgs ? null, ... }:
#assert pkgs != null;
let
  pkgs_base = if pkgs != null then pkgs else (import <nixpkgs> { inherit host_system; });
  pkgs_ = pkgs_base // self;
  callPackage = pkgs_.lib.callPackageWith(pkgs_);
  self = rec {
    inherit callPackage host_system;
    pkgs = pkgs_;
    arch32 = (import ./default.nix { host_system = "i686-linux"; inherit pkgs;});

    start_nix = callPackage ./pkgs/start_nix {};

    nft_prom = callPackage ./pkgs/nft_prom {};
    planarally = callPackage ./pkgs/planarally {};
    aiohttp-security = callPackage ./pkgs/aiohttp-security {inherit (pkgs.python3Packages) aiohttp buildPythonPackage cryptography setuptools;};
    
    SH_blk_chk = callPackage ./pkgs/blk_chk {};
    SH_scripts = callPackage ./pkgs/scripts {};
    SH_sys_scripts = callPackage ./pkgs/sys_scripts {};
    SH_udev_containers = callPackage ./pkgs/udev_containers {};

    SH_dep_gbase = callPackage ./pkgs/dep/gbase {};
    SH_dep_ggame = callPackage ./pkgs/dep/ggame {name = "ggame"; LINKNAME = "ggame/64"; is32=false;};
    SH_dep_ggame_rg = callPackage ./pkgs/dep/ggame/rg.nix {ggame = SH_dep_ggame; is32 = false;};
    SH_dep_ggame32 = callPackage ./pkgs/dep/ggame {pkgs = arch32.pkgs; name = "ggame32"; LINKNAME = "ggame/32"; is32=true; };
    SH_dep_ggame32_rg = callPackage ./pkgs/dep/ggame/rg.nix {ggame = SH_dep_ggame32; is32 = true;};
    SH_dep_java8 = callPackage ./pkgs/dep/java8.nix {};
    SH_dep_java17 = callPackage ./pkgs/dep/java17.nix {};
    SH_dep_java21 = callPackage ./pkgs/dep/java21.nix {};
  };
in pkgs_

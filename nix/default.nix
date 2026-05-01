# Usage:
# $ nix build -I R=/etc/site/nix --impure --expr "(import <R> {}).host.liel"
# $ nix build -I R=/etc/site/nix --impure --expr "(import <R> {}).hosts"

{pkgs ? ((import ./lib/base_imports.nix).nixpkgs "") {}, ...}: let
  inherit (pkgs) stdenv lib;
  inherit (lib.attrsets) mapAttrs;
  inherit (stdenv) mkDerivation;
  
  hostSys = mapAttrs (n: h: h.system) (import ./host);
  hosts = mkDerivation {
    name = "_site_hosts";
    buildInputs = with hostSys; [bw0 liel uiharu nova keiko ika yalda jibril kokoro];
    phases = ["buildPhase"];
    buildPhase = ''
      mkdir $out
      cd $out
      for inp in $buildInputs; do
        ln -s "$inp" .
      done
'';
  };
in {
  host = hostSys;
  inherit hosts;
}

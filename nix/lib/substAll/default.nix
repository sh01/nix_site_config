# We've got substituteAllFiles at home!
{lib, stdenv, name, src, attrs, substs, ...}:
let
  inherit (builtins) concatLists concatStringsSep;
  inherit (lib.attrsets) mapAttrsToList;
  subStr = concatStringsSep " " (concatLists (mapAttrsToList (k: v: ["--subst-var" "'${k}'"]) substs));
in stdenv.mkDerivation (substs // {
  inherit name src;
  buildPhase = ''
    mkdir "$out"
    cp -a ./* "$out/"
    echo ${subStr}
    for fn in $(find "$out" -type f); do
      substituteInPlace "$fn" ${subStr}
    done
'';
}// attrs)

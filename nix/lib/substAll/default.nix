# We've got substituteAllFiles at home!
{stdenv, name, src, vars, ...}: stdenv.mkDerivation (vars // {
  inherit name src;
  buildPhase = ''
    mkdir "$out"
    cp -a ./* "$out/"
    find "$out" -type f -exec substituteAllInPlace '{}' ';'
'';
})

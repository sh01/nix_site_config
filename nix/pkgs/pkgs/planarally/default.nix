{ pkgs, fetchurl, ...}: let
  ppkgs = (pkgs.callPackage ../.. {});
in pkgs.stdenv.mkDerivation rec {
  pname = "planarally";
  version = "2025.1.1";

  src = fetchurl {
    url = "https://github.com/Kruptein/PlanarAlly/releases/download/${version}/planarally-bin-${version}.tar.gz";
    hash = "sha256-/UC4Q+tBsdRw4MbLSreYUOAWawzG2YbSpRc+dLEbAbY=";
  };

  pPython = (pkgs.python3.withPackages(ps: with ps; [
    aiohttp
    aiohttp-session
    ppkgs.aiohttp-security
    peewee
    pydantic_1
    bcrypt
    python-socketio
    pillow
  ]));

  wName = "run_planarally.py";
  runPA = ./run_planarally.py;
  installPhase = ''
    mkdir -p "$out/pa/static/mods"
    cp -r "./" "$out/pa"

    cp "$runPA" "$out"/pa/

    mkdir "$out/bin"
    wp="$out/bin/${wName}"
    substitute "${runPA}" "$wp" --replace-fail "@@python3@@" "${pPython}/bin/python3"
    chmod a+x "$wp"
'';
}

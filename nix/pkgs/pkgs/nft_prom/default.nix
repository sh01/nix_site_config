{ pkgs, python3Packages, ...}:
let
  python = pkgs.python3;
  pypkgs = python3Packages;
  #nft = (pkgs.callPackage ../nftables-0.9.2/default.nix {});
in pypkgs.buildPythonPackage rec {
  pname = "nft_prom";
  build-system = [ python3Packages.setuptools ];
  pyproject = true;
  version = "0";
  propagatedBuildInputs = [pypkgs.aiohttp pypkgs.netifaces pkgs.nftables];
  src = ./py;
}

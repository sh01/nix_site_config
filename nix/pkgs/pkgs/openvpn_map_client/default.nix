{ pkgs, lib, clients, gateway4, gateway6, ...}:

pkgs.replaceVars ./openvpn_map_client.py {
  name = "SH_openvpn_map_client";
  dir = "bin";
  python = pkgs.python;
  inherit gateway4 gateway6;
  client_config = lib.strings.concatStringsSep ",\n" clients;

  isExecutable = true;
}

{ lib, pkgs, sysPkgs, rks, uks, srvs, l, idx, ...}:
let
  vars = l.vars;
  slib = (l.call ../lib {});
  inherit (lib.trivial) toHexString;
in {
  imports = with l.conf; [
    default
    site
    (l.call ./containers_common.nix)
  ];

  systemd.services = srvs;

  ### User / Group config
  users = let
    us = with vars.userSpecs { keys = { sh = uks; sh_cbrowser = uks;};}; default ++ [ sh_x sh_cbrowser ];
  in {
    users = (slib.mkUsers us) // {
      root.openssh.authorizedKeys.keys = rks;
    };
    groups = (slib.mkGroups us);
    inherit (slib.mkUserGroups {}) enforceIdUniqueness;
  };

  environment.etc."resolv.conf" = l.dns.resolvConfCont;
  networking = {
    firewall.enable = false;
    useNetworkd = true;
    search = l.dns.conf.search;
  };
  systemd.network.networks = {
    "localhost" = {
      matchConfig = { Name = "eth0"; };
      networkConfig = {
        ConfigureWithoutCarrier = true;
      };
      enable = true;
      address = ["10.231.1.${toString idx}/24" "fd00:ffff::${toHexString idx}/64"];
      routes = [{
        Gateway = "10.231.1.1";
      } {
        Destination = "fd9d:1852:3555::/48";
        Gateway = "fd00:ffff::1";
      }];
    };
  };

  environment.systemPackages = with pkgs; [
    (pkgs.callPackage ../pkgs/pkgs/scripts {})
    # 2025-03-10: Needs >=32GB ram to build
    #firefox
    chromium
  ] ++ sysPkgs;
}

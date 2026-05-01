{l, ...}:
let
  conf = (l.call ./wg0_config.nix {});
  confPath = conf.file;
  ifn = "c_wg0";
  self = (l.call ./base.nix {
    inherit ifn;
    wgAddr = l.hostRec.addr;
    scriptUp = ''
        wg syncconf "${ifn}" "${confPath}"
        wg set "${ifn}" listen-port ${toString conf.port} private-key "/etc/wireguard/x.key"
    '';
  });
in self


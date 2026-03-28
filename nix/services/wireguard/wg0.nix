{l, ...}:
let
  conf = (l.call ./wg0_config.nix {});
  self = (l.call ./base.nix {
    ifn = "c_wg0";
    confPath = conf.file;
    wgPort = conf.port;
    wgAddr = l.hostRec.addr;
  });
in self


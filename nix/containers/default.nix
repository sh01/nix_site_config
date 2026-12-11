{pkgs, lib, emounts?{}, extraSrv?{}, l, ...}:
let
  inherit (builtins) replaceStrings foldl';
  inherit (lib.trivial) toHexString;
  inherit (lib) mkForce;
  inherit (lib.attrsets) recursiveUpdate;
  bbMounts = {
    "/tmp/.X11-unix" = {
      isReadOnly = true;
    };
    #"/run/users" = {
    #  hostPath = "/run/users";
    #  isReadOnly = true;
    #};
    "/home/stash".isReadOnly = true;
    "/run/pulse".isReadOnly = false;
    "/run/pipewire".isReadOnly = false;
  } // emounts;
  devMounts = {
    "/dev/dri".isReadOnly = true;
    "/dev/input".isReadOnly = true;
    "/run/udev/data".isReadOnly = true;
  };
  chAddr = num: "10.231.1.${toString num}";
  chAddr6 = num: "fd00:ffff::${toHexString num}";
  net = num: {
    localAddress = (chAddr num) + "/24";
    localAddress6 = (chAddr6 num) + "/120";
    privateNetwork = true;
  };
  netD = num: {
    localAddress = (chAddr num);
    hostAddress = (chAddr 1);
    privateNetwork = true;
  };
  lpkgs = pkgs.callPackage ../pkgs {};
  mpkgs = pkgs.callPackage ../pkgs/pkgs/meta {};
  cScripts = l.call ./scripts {};
in rec {
  sysPkgsBase = with pkgs; with (pkgs.callPackage ../pkgs/pkgs/meta {}); [
    base
    less
    file
    zsh
    hexedit
    lsof
    binutils
    patchelf
    screen
    strace
    tmux
    git
    python3
    mpkgs.emacs_packages
    psmisc

    #unar
    unzip
    p7zip

    xclip xsel
  ];
  sysPkgsPrsw = sysPkgsBase ++ (with lpkgs; let
    wineA = x: x.override {netapiSupport = false;};
  in [
    SH_dep_ggame
    SH_dep_ggame32
    
    wineWowPackages.fonts
    wineWowPackages.stableFull
    samba # ntlm_auth used by wine
    gamescope
    dxvk_2
    vkd3d-proton
    
    lutris-free
    
    # Minecraft 1.12.2
    SH_dep_java8
    # Minecraft 1.18.2
    SH_dep_java17
    # Minecraft 1.21.1 server
    SH_dep_java21
    
    winetricks
    vulkan-loader
    vulkan-tools
    # Binaries used by libs
    pkgs.xorg.xrandr
    zenity
    xdg-utils
    xdg-user-dirs
  ]);
  
  devAllow = {
    allowedDevices = [
      { modifier = "rw"; node = "char-drm";}
      # Joysticks/pad(-likes)
      # Potentially dangerously broad, but we have to for now.
      { modifier = "rw"; node = "char-input";}
      # More specific variant of the above; ineffective as of 2022-10-15 (systemd bugs?)
      { modifier = "rw"; node = "/dev/input/js*";}
      { modifier = "rw"; node = "/dev/input/by-id/*_Controller_*";}
      { modifier = "rw"; node = "/dev/input/by-id/*joystick";}
    ];
  };

  interfaces = {
    "ve-prsw".useDHCP = false;
    "ve-prsw-net".useDHCP = false;
    "ve-browsers".useDHCP = false;
  };

  mkCont = idx: name: f: args: ovr: net: let
    sname = replaceStrings ["-"] ["_"] name;
    dS = "dev ve-'${name}'";
    netd = if net then (netD idx) else {};
  in {
    containers."${name}" = {
      config = l.call f (args // {inherit idx;});
      autoStart = true;
      timeoutStartSec = "256y";
    } // netd // ovr;
    systemd.services."container@${name}".postStart = mkForce ''
      set +e
      ip -4 addr add "${chAddr 1}" ${dS}
      ip -6 addr add "${chAddr6 1}" ${dS}
      ip -4 route add "${chAddr idx}" ${dS}
      ip -6 route add "${chAddr6 idx}" ${dS}
      '';
    boot.kernel.sysctl."net.ipv6.conf.all.forwarding" = mkForce true;
  };
  
  c = rks: uks: {
    browsers = mkCont 2 "browsers" ./browsers.nix {inherit rks uks; sysPkgs = sysPkgsBase; srvs = extraSrv;} ({
      bindMounts = {
        "/home/browsers" = {
          hostPath = "/home/browsers";
          isReadOnly = false;
        };
      } // bbMounts;
    }) true;
    prsw = mkCont 3 "prsw" ./prsw.nix {inherit rks uks; sysPkgs = sysPkgsPrsw; srvs = extraSrv;} ({
      bindMounts = {
        "/home/prsw" = {
          hostPath = "/home/prsw";
          isReadOnly = false;
        };
      } // bbMounts // devMounts;
    } // devAllow) true;
    prsw_net = mkCont 4 "prsw-net" ./prsw.nix {inherit rks uks; sysPkgs = sysPkgsPrsw; srvs = extraSrv;} ({
      bindMounts = {
        "/home/prsw_net" = {
          hostPath = "/home/prsw_net";
          isReadOnly = false;
        };
      } // bbMounts // devMounts;
    } // devAllow) true;
  };
  
  c_vpn = rec {
    upAddr = (chAddr 1);
    upAddr6 = (chAddr6 1);
    vNet = (net 5);
    vAddr = (chAddr 5);
    cNet = (net 6);
    cAddr = (chAddr 6);
    cAddr6 = (chAddr6 6);
    brDev = "lc_br_vu";
    cont = inCfg: inOver: {
      "vpn-up" = {
        config = (l.call ./vpn_up.nix {inherit upAddr cAddr; sysPkgs = sysPkgsBase;});
        timeoutStartSec = "256y";
        enableTun = true;
        autoStart = true;
        hostBridge = brDev;
      } // vNet;
      "vpn-in" = {
        config = (l.call ./vpn_in.nix {inherit upAddr vAddr; sysPkgs = sysPkgsBase;}) // inCfg;
        timeoutStartSec = "256y";
        autoStart = true;
        hostBridge = brDev;
      } // cNet // inOver;
    };
    
    br = {
      "${brDev}" = { interfaces = [];};
    };
    
    ifaces."${brDev}" = {
      ipv4 = {
        addresses = [{address = upAddr; prefixLength = 32; }];
        routes = [
          { address = vAddr; prefixLength = 32;}
          { address = cAddr; prefixLength = 32;}
        ];
      };
      ipv6 = {
        addresses = [{address = upAddr6; prefixLength = 128;}];
        routes = [{ address = cAddr6; prefixLength = 128;}];
      };
    };
  };

  _termNS = ssh_pub: (c [ssh_pub.root] ssh_pub.cont_users);
  termCBrowsers = ssh_pub: with (_termNS ssh_pub); foldl' recursiveUpdate {} [browsers];
  
  termC = ssh_pub: with (_termNS ssh_pub);
    foldl' recursiveUpdate {} [
      prsw prsw_net
      browsers
    ];

  # TODO-maybe: Add some more functional way to derive this config.
  sshConfig = ''
Host cbrowser
HostName 10.231.1.2
SendEnv DISPLAY
  
Host prsw
HostName 10.231.1.3
SendEnv DISPLAY

Host prsw_net
HostName 10.231.1.4
SendEnv DISPLAY
'';
  
  # Systemd service setup
  termS = {
    user.services = {
      "containers_setup_auth" = rec {
        description = "Container X11 auth setup";
        partOf = [ "graphical-session.target" ];
        wantedBy = partOf;
        path = with pkgs; [openssh xorg.xauth];
        serviceConfig = {
          ExecStart = cScripts.fSetupAuth;
          Restart = "on-failure";
          RemainAfterExit = "yes";
        };
      };
    };
  };
}

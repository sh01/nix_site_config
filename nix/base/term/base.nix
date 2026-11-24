{pkgs, config, l, ...}:
let
  inherit (pkgs.lib) mkDefault;
  slib = (l.call ../../lib {});
  vars = (l.call ../../base/vars.nix {});
in {
  imports = [
    ../../services/prom_exp_node.nix
    ./redshift.nix
    ./gui_xorg.nix
    ./gui_wayland.nix
    (l.call ./login)
    ../sys_pipewire_user.nix
    ../sys_pulseaudio_user.nix
  ];

  services = {
    pulseaudio = {
      enable = !config.services.pipewire.enable;
      support32Bit = true;
    };
    
    libinput = {
      enable = true;
      touchpad.scrollMethod = "edge";
      mouse.scrollMethod = "edge";
    };
    
    xserver = {
      desktopManager = {
        xfce = {
          enableScreensaver = false;
        };
      };
    };
    
    dnsmasq = {
      enable = true;
      settings = {
        interface = "lo";
        listen-address = "10.231.1.1";
        except-interface = ["eth_wifi" "eth_lan" "tun_msvpn"];
        server = ["/s/16.10.in-addr.arpa/5.5.5.3.2.5.8.1.d.9.d.f.ip6.arpa/fd9d:1852:3555:101::1"] ++ l.dns.conf.nameservers;
      };
    };
  };
  
  # xsecurelock setup.
  programs = {
    "nix-index".enable = true;
  };
  
  networking = {
    search = l.dns.conf.search;
    usePredictableInterfaceNames = false;
    nat = {
      enable = true;
      internalInterfaces = ["ve-+"];
      externalInterface = "eth_lan";
    };
  };
  
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
    bluetooth.enable = false;
  };
  
  boot = {
    #loader.grub.enable = false;
    enableContainers = true;
    postBootCommands = ''
LS=/run/current-system/sw/share/local
if [ -x $LS/setup_user_dirs] . $LS/setup_user_dirs
'';
    # DMA attack mitigation
    blacklistedKernelModules = ["firewire_ohci" "firewire_core" "firewire_sbp2"];
  };

  ### User / Group config
  # Define paired user/group accounts.
  # Manually provided passwords are hashed empty strings.
  users = slib.mkUserGroups (with vars.userSpecs {
    u2g = {
      sh = ["sh_cbrowser"];
    };
  }; default ++ [openvpn prsw prsw_net sh_x sh_cbrowser stash]);
  
  security =
    let
      sconf = ''
sh    ALL=(prsw,sh_cbrowser) NOPASSWD: ALL
'';
    in {
      sudo-rs.extraConfig = sconf;
      sudo.extraConfig = sconf;
  };
}

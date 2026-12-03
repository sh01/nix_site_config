{config, lib, pkgs, l, ...}:
let
  inherit (lib) mkDefault mkForce;
  # Recursively read all files from ./etc and build an environment.etc value.
  med = let bp = (builtins.toString ../../etc); in p: if p == "" then bp else bp  + "/" + p;
  pdir = (p:
  let
    dd = (builtins.readDir (builtins.toPath (med p)));
  in
    builtins.foldl' (x: y: x // y) {} (map (n:
    let
      fp = (builtins.toPath (med sp));
      sp = (p + "/" + n);
    in
      if dd."${n}" == "directory"
      then (pdir sp)
      else { "${sp}" = { text = (builtins.readFile fp); }; })
    (builtins.attrNames dd)
  ));
in rec {
  environment.etc = pdir ".";
  environment."stub-ld".enable = false;

  imports = [
    ./terminfo.nix
    ./channel.nix
    ./kbd.nix
    ./default_opts.nix
    ./default_fonts.nix
    ./vuln_mitigations.nix
    (l.call ../lib/hosts/wg.nix {})
  ];
  
  environment.shells = [ "/run/current-system/sw/bin/zsh" ];
  environment.systemPackages = with pkgs; [ stdenv ];
  users.defaultUserShell = "/run/current-system/sw/bin/zsh";
  
  security = {
    sudo.enable = false;
    sudo-rs = {
      enable = true;
      execWheelOnly = true;
    };
    pam = {
      services = {
        su.requireWheel = true;
        sudo.requireWheel = true;
        sudo-rs.requireWheel = true;
      };
      loginLimits = [
        # Default file nr ulimit is low enough to give nix trouble during large builds; raise it.
        {
          domain = "*";
          type = "soft";
          item = "nofile";
          value = "16384";
        }
      ];
    };
    
    # needed for nix sandboxing, unfortunately.
    # allowUserNamespaces = false;
  };
  boot.kernel.sysctl = {
    "kernel.unprivileged_bpf_disabled" = 1;
    "fs.suid_dumpable" = 1;
    "kernel.dmesg_restrict" = 0;
  };
  
  environment.shellAliases = {
    grep = "grep --color=auto";
    ls = "ls --color=auto --time-style=long-iso";
    "vulnix-s" = "/run/current-system/sw/bin/vulnix -w /etc/vulnix/whitelist_default --system";
    eza = "eza --time-style=long-iso";
    ezl = "eza --long";
    ezT = "eza --tree";
    ezlT = "eza --long --tree";
    
    up = "PAGER=cat";
    
    hd = "hexdump -C";
    he = "hexedit --color";
    
    ne = "PAGER=cat nix-env";
    ns = "PAGER=cat nix-store";
    nix = "PAGER=cat nix";
    
    jctl = "journalctl -o short-iso --no-hostname";
    
    mp2mca = "mplayer2 -af resample=48000:1:2,hrtf -channels 6";
    ga = "git-annex";
  };
  environment.variables = {
    NIX_HOST = "${l.hostname}";
    NIXOS_CONFIG = "/etc/site/nix/lib/host_config.nix";
  };

  # Local package includes.
  environment.pathsToLink = ["/local" "/share/local"];
  
  programs.zsh = {
    enable = true;
    shellAliases = environment.shellAliases // {
      h = "fc -l -i 0";
    };
    syntaxHighlighting.enable = true;
    shellInit = (builtins.readFile ./shell_env.sh);
    histFile = "$XDG_STATE_HOME/zsh/history";
  };
  # Fix to do attrset
  programs.ssh.knownHosts = let
    f = n: r: {
      hostNames = r.names;
      publicKey = r.pub.ssh;
    };
  in
    lib.attrsets.mapAttrs f l.hostsTable;

  nixpkgs.config.packageOverrides = pkgs: {
    # We don't need this.
    grub2 = pkgs.grub2.override { zfsSupport = false; };
    # Don't pull in a full gtk stack for this.
    gnupg = pkgs.gnupg.override { guiSupport = false; };

    # Put procps below coreutils for uptime(1).
    procps = pkgs.lib.hiPrio pkgs.procps;
    # Add postgres support to dspam.
    dspam = pkgs.dspam.override { withPgSQL = true; postgresql=pkgs.postgresql96; };
    # Take configs from /etc/ircd so we can override MOTD files.
    #charybdis = pkgs.stdenv.lib.overrideDerivation pkgs.charybdis (a: {
    #  configureFlags = a.configureFlags ++ ["--sysconfdir=/etc/ircd"];
    #});
  };
  
  nixpkgs.overlays = [
    (self: super: {
      # Just asking for problems and vulnerabilities.
      zeroconfSupport = false;
      # We don't use ZFS.
      zfsSupport = false;
    })
  ];

  ##### Internationalisation properties
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocales = ["en_US.UTF-8/UTF-8" "en_GB.UTF-8/UTF-8" "en_DK.UTF-8/UTF-8" "en_IE.UTF-8/UTF-8" "en_US/ISO-8859-1" "en_DK/ISO-8859-1" "en_IE/ISO-8859-1" "en_IE@euro/ISO-8859-15" ];
  };
  console = {
    font = "Lat2-Terminus16";
  };

  services = {
    udisks2.enable = lib.mkOverride 90 false;
    tumbler.enable = mkForce false;
    
    logind.settings.Login = {
      HandleLidSwitch = "lock";
      KillUserProcesses = false;
    };
    cron.enable = true;

    earlyoom = {
      enable = true;
      freeMemThreshold = 5;
      freeMemKillThreshold = 4;
      extraArgs = [
        "-p"
        "--ignore-root-user"
        "--prefer" "((^|/)(gcc|cc1plus|clang|ld|make|java|chromium|zip|wine|Warframe))|(build|exe$|windows)"
        "--avoid" "(^|/)(sshd|tmux|zellij|greetd|systemd|zsh|kitty|kitten)"
      ];
    };

    openssh = {
      enable = true;
      settings.PasswordAuthentication = false;
      hostKeys = [
        { path = "/etc/ssh/ssh_host_mldsa44_ed25519_key"; type = "mldsa44-ed25519"; }
        { bits = 4096; path = "/etc/ssh/ssh_host_rsa_key"; type = "rsa"; }
        { path = "/etc/ssh/ssh_host_ed25519_key"; type = "ed25519"; }
      ];
    };

    # NTP
    timesyncd.enable = false;
    chrony = {
      #enable = true;
    };
    gvfs.package = pkgs.gvfs.override { gnomeSupport = false; };
    xserver = {
      enableCtrlAltBackspace = true;
      videoDrivers = [];
    };
  };

  #### Nixpkgs
  nixpkgs.config.allowUnfree = false;
  nixpkgs.config.permittedInsecurePackages = [ "python-2.7.18.7" "python-2.7.18.8" "python-2.7.18.12" ];

  ##### Nix source and build config
  nix = {
    settings = {
      experimental-features = "nix-command flakes";
      flake-registry = "";
      require-sigs = true;
      trusted-public-keys = lib.mkForce [];
      trusted-substituters = lib.mkForce [];
      use-xdg-base-directories = true;
      show-trace = true;
      keep-going = true;
      preallocate-contents = true;
      # Nix is currently aggravating about not accepting empty values here: https://github.com/NixOS/nix/blob/master/scripts/download-from-binary-cache.pl.in#L240
      # Give it one that allows it to fail-fast, instead.
      substituters = lib.mkForce ["file:///var/local/nix/cache"];
      hashed-mirrors = ["https://tarballs.nixos.org"];
      # Enable easy rebuilding
      keep-outputs = true;

      cores = mkDefault 0;
      allowed-users = [ "@nix-users" ];
    };
    #daemonIONiceLevel = 2;
    #daemonNiceLevel = 2;
    daemonCPUSchedPolicy = "idle";
    daemonIOSchedClass = "idle";
    extraOptions = ''
keep-env-derivations = true
substitute = false
build-use-substitutes = false
trusted-public-keys = foo:uX203jWszivwkcB7Ig0EjJKnu38oIgbNw01e1M4GGtI=
'';
  };
  #### Nix setup scripts
  system.activationScripts = {
    cache_perms = lib.stringAfter ["users" "groups"] ''
git=${pkgs.git}/bin/git
if [ -d /var/cache/ ]; then
  chmod go+rx /var/cache
  BD=/var/cache/nix_mirror
  if [ -d "$BD" ]; then
    D="$BD/tar"
    if [ ! -d "$D" ]; then
      mkdir -p "$D"
      chown nix_mirror:nix_mirror "$D"
    fi

    for SD in site nixpkgs; do
      D="$BD/$SD"
      if [ ! -d "$D" ]; then
        mkdir "$D"
        cd "$D"
        $git init --bare
        chown -R nix_mirror:nix_mirror "$D"
      fi
    done
  fi
fi
'';
  };
  system.includeBuildDependencies = mkDefault true;

  hardware.enableRedistributableFirmware = true;
  #### Nix firewall
  networking = {
    # Doesn't work right on other hosts due to use of static ifaces.
    nftables.checkRuleset = false;

    useDHCP = false;
    networkmanager.enable = false;
    usePredictableInterfaceNames = false;
    firewall = {
      allowPing = true;
      rejectPackets = true;
    };
    # Prevent dangerous distri hosts from being contacted.
    extraHosts = "127.255.0.1 cache.nixos.org";
  };

  systemd.network.netdevs."c_wg0".netdevConfig = {
    Name = "c_wg0";
    Kind = "tun";
  };
  systemd.coredump.enable = false;
  
  services.resolved.enable = false;

  #### Per-program config
  programs.ssh.startAgent = false;

  ######## X-windows things
  #### Docs
  documentation = {
    dev.enable = true;
    man.generateCaches = true;
    nixos.includeAllModules = true;
  };
}

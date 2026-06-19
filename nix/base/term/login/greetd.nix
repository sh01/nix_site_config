{config, lib, pkgs, ...}:
let
  vts = [1 2 3 4];
  pkg = pkgs.greetd;
  
  inherit (builtins) foldl';
  inherit (lib) mkDefault;
  inherit (lib.attrsets) recursiveUpdate;
  inherit (pkgs) writeShellScript;
  
  settingsFormat = pkgs.formats.toml {};
  xinit = writeShellScript "xinit.sh" ''
systemctl --user import-environment DISPLAY XAUTHORITY XDG_SESSION_ID XDG_VTNR XDG_SEAT XDG_SEAT_PATH XDG_SESSION_DESKTOP XDG_CURRENT_DESKTOP
systemctl --user stop redshift.service nixos-fake-graphical-session.target || true
systemctl --user start nixos-fake-graphical-session.target
exec "$@"
'';
  xsWrap = writeShellScript "run_x11.sh" ''
exec startx "${xinit}" "$@"
'';
  
  confBase = {
    services.displayManager.enable = mkDefault true;
    security.pam.services.greetd = {
      allowNullPassword = true;
      startSession = true;
    };
    environment.systemPackages = with pkgs; [pkg tuigreet];
    
    systemd.defaultUnit = "graphical.target";
    
    # Create directories potentially required by supported greeters
    # See https://github.com/NixOS/nixpkgs/issues/248323
    systemd.tmpfiles.rules = [
      "d '/var/cache/tuigreet' - greeter greeter - -"
    ];
    
    users.users.greeter = {
      isSystemUser = true;
      group = "greeter";
    };
    
    users.groups.greeter = { };
  };
  settingsBase = {
    default_session = {
      user = "greeter";
    };
    terminal = {
      switch = false;
    };
  };
  confP = tidx: let
    tty = "tty${toString tidx}";
    settings = recursiveUpdate settingsBase {
      terminal.vt = toString tidx;
      default_session.command = "${pkgs.tuigreet}/bin/tuigreet --greeting 'Login VT${toString tidx}' --time --time-format '%Y-%m-%d %H:%M:%S' --prompt-padding 0 --user-menu --remember --remember-user-session --xsession-wrapper '${xsWrap}'";
    };
  in {
    systemd.services = {
      "autovt@${tty}".enable = false;
      "greetd@${tty}" = {
        unitConfig = {
          Wants = [
            "systemd-user-sessions.service"
          ];
          After = [
            "systemd-user-sessions.service"
            "getty@${tty}.service"
          ];
          Conflicts = [
            "getty@${tty}.service"
          ];
        };
        
        serviceConfig = {
          ExecStart = "${lib.getExe pkg} --config ${settingsFormat.generate "greetd@${tty}.toml" settings}";
          Restart = "always";
          
          # Defaults from greetd upstream configuration
          IgnoreSIGPIPE = false;
          SendSIGHUP = true;
          TimeoutStopSec = "30s";
          KeyringMode = "shared";
          
          Type = "idle";
        } // {
          StandardInput = "tty";
          StandardOutput = "tty";
          # Without this errors will spam on screen
          StandardError = "journal";
          
          # Without these bootlogs will spam on screen
          TTYPath = "/dev/${tty}";
          TTYReset = true;
          TTYVHangup = true;
          TTYVTDisallocate = true;
        };
        
        # Don't kill a user session when using nixos-rebuild
        restartIfChanged = false;
        
        wantedBy = [ "graphical.target" ];
      };
    };
  };
  config = foldl' recursiveUpdate confBase (map confP vts);
in config

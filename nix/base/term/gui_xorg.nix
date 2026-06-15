{pkgs, ...}: {
  services = {
    displayManager = {
      sddm = {
        enable = true;
        enableHidpi = true;
      };
    };
    
    xserver = {
      enable = true;
      
      displayManager = {
        sx.enable = true;
        startx.enable = true;
      };
      
      desktopManager = {
        xfce = {
          enable = true;
        };
      };
      
      # Broken 2016-04-24 16.03.581.e409886
      #exportConfiguration = true;
      serverFlagsSection = ''
Option "BlankTime" "600"
Option "StandbyTime" "0"
Option "SuspendTime" "900"
Option "OffTime" "1800"
'';
    };
  };
  
  programs."xss-lock" = {
      enable = true;
      extraOptions = [''-l''];
      lockerCommand = ''env XSECURELOCK_PASSWORD_PROMPT=time_hex XSECURELOCK_SHOW_DATETIME=1 XSECURELOCK_DATETIME_FORMAT='%%Y-%%m-%%d %%H:%%M:%%S' XSECURELOCK_SHOW_HOSTNAME=1 XSECURELOCK_SHOW_USERNAME=1 ${pkgs.xsecurelock}/bin/xsecurelock'';
  };
  
  systemd.user.services."xss-lock" = {
    startLimitIntervalSec = 0;
    serviceConfig = {
      RestartSec = "2s";
    };
  };
}

{lib, ...}: let
  inherit (lib) mkForce;
  autostart = { wantedBy = [ "multi-user.target" ]; };
in {
  services.pipewire = {
    enable = true;
    socketActivation = false;
    systemWide = true;
    
    audio.enable = true;
    alsa.enable = true;
    pulse.enable = true;
    alsa.support32Bit = true;

    wireplumber.enable = true;
  };

  # Use regular controlled daemon startup
  systemd.services = {
    "pipewire" = autostart;
    "pipewire-pulse" = autostart;
  };
}

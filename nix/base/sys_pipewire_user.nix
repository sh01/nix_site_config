{config, lib, ...}: {
  # Grabbed from nixos/modules/services/desktops/pipewire/pipewire.nix; unconditional
  users = {
    users.pipewire = {
      uid = config.ids.uids.pipewire;
      group = "pipewire";
      extraGroups = [
        "audio"
        "video"
      ]
      ++ lib.optional config.security.rtkit.enable "rtkit";
      description = "PipeWire system service user";
      isSystemUser = true;
      home = "/var/lib/pipewire";
      createHome = true;
    };
    groups.pipewire.gid = config.ids.gids.pipewire;
  };
}

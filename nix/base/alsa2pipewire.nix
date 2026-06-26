{pkgs, config, ...}:
# /etc/asound.conf for forwarding to pipewire
# This is copied from modules.config.pipewire; we can't get that one without the full pw package, which we don't need here.
let
  pkgPW = config.services.pipewire.package;
  pkgPW32 = pkgs.pkgsi686Linux.pipewire;
in {
  environment.etc = {
    "alsa/conf.d/49-pipewire-modules.conf" = {
      text = ''
          pcm_type.pipewire {
            libs.native = ${pkgPW}/lib/alsa-lib/libasound_module_pcm_pipewire.so ;
            libs.32Bit = ${pkgPW32}/lib/alsa-lib/libasound_module_pcm_pipewire.so ;
          }
          ctl_type.pipewire {
            libs.native = ${pkgPW}/lib/alsa-lib/libasound_module_ctl_pipewire.so ;
            libs.32Bit = ${pkgPW32}/lib/alsa-lib/libasound_module_ctl_pipewire.so ;
          }
        '';
    };
    
    "alsa/conf.d/50-pipewire.conf" = {
      source = "${pkgPW}/share/alsa/alsa.conf.d/50-pipewire.conf";
    };
    
    "alsa/conf.d/99-pipewire-default.conf" = {
      source = "${pkgPW}/share/alsa/alsa.conf.d/99-pipewire-default.conf";
    };
  };
  # We skip linking configs -> /etc/pipewire here. It should not be crucial for clients.
}

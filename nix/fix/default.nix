{ ... }:
let
  pyfix = {
    packageOverrides = pf: pp: {
      # Tests borked as of 23.05
      pygame-gui = pf.pygame-gui.overridePythonAttrs (old: { doCheck = false; });
    };
  };
in {
  nixpkgs.overlays = [
    (self: sup: {
      # Tests borked as of 24.05
      prometheus = sup.prometheus.overrideAttrs (old: { doCheck = false; });
      prometheus_2 = sup.prometheus_2.overrideAttrs (old: { doCheck = false; });
      # Purge unnecessary deps
      samba = null;
      
      zeroconfSupport = false;
      avahiSupport = false;
      
      #waylandSupport = false;
      
      withNvcodec = false;
      withNvdec = false;
      nv-codec-headers-9 = null;
      nv-codec-headers-10 = null;
      nv-codec-headers-11 = null;
      nv-codec-headers-12 = null;

      mpv-unwrapped = sup.mpv-unwrapped.override { nv-codec-headers-11 = null; waylandSupport = false;};
      # We're not using firewire, and this has broken historically.
      ffadoSupport = false;
    })
  ];
}

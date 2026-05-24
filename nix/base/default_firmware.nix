{...}: {
  nixpkgs.overlays = [
    (self: up: {
      linux-firmware = up.linux-firmware.overrideAttrs (_: prev: {
        version = "20260110";
        src = prev.src // {
          hash = "sha256-SOBRZttTn07o0prJ0japRELFsbGhYKlm9v5rQr1xQzE=";
        };
      });
    })
  ];
}

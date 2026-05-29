# Logitech Marble tweaks
{...}: {
  services.xserver = {
      extraConfig = ''
      Section "InputClass"
        Identifier "Logitech USB Trackball"
        Driver "libinput"
        Option "ButtonMapping" "1 0 3 4 5 6 7 0 2"
        Option "ScrollMethod" "button"
        Option "ScrollButton" "8"
        Option "HorizontalScrolling" "false"
      EndSection
'';
  };
}

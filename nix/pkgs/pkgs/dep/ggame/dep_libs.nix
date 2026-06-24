{lib, pkgs, is32}: with pkgs // pkgs.xorg; map lib.getLib [
  # base libs.
  glibc libcxx stdenv.cc.cc curl.out glew.out glew110.out libpng zlib freetype eject bzip2.out xz.out gmp
  libpng12 # Portal 1
  # strings
  libidn2
  # Device access
  udev
  libpciaccess
  # OS stuff
  libcap
  lsb-release
  # Weird services
  systemd dbus
  # SDL1
  SDL SDL_sound SDL_mixer SDL_image SDL_gfx SDL_net SDL_ttf
  # SDL2
  SDL2 SDL2_mixer SDL2_image SDL2_gfx SDL2_net SDL2_ttf
  # Graphics stuff.
  libgbm
  libX11 libXcomposite libXcursor libXinerama libXrandr libXdamage libXfixes libXau libXdmcp libXi libXScrnSaver libXtst libGL libGLU libXxf86vm libXi libXext libXaw libXmu atk libXft libXt libXrender gdk-pixbuf cairo fontconfig freeglut libSM libICE libdrm
  libxkbcommon libxcb libxshmfence
  libXpm.out
  vulkan-loader
  # Wayland graphics stuff (why).
  wayland
  # Video playback
  smpeg
  ## toolkits
  # gnome3.gtk
  ncurses5
  ncurses6
  gnome2.GConf pango.out glib gtk2-x11 gtk3-x11
  glib.out
  icu
  # Audio stuff.
  alsa-lib libpulseaudio openal alsa-plugins libvorbis libogg libsndfile.out flac.out libmad fluidsynth flite
  # Networking
  nss nspr libpsl
  # File parsing
  bzip2.out zziplib xz expat lz4
  libjpeg.out libjpeg_original.out libtiff.out libwebp libmodplug libyaml
  # DBs
  sqlite.out
  # Printers ... why?
  cups
  # Crypto
  # (openssl_1_0_2.overrideAttrs ignoreVulns).out
  libgcrypt nettle openssl.out libkrb5 openldap gnutls.out libxcrypt-legacy
  # misc
  util-linux.out util-linux libgpg-error libffi
  # Goldberg steam emu
  # protobuf3_9
  protobuf
  util-linux.out at-spi2-atk at-spi2-core
] ++
  # 2024-03-07: Broken on x86
  lib.optionals (!is32) [python3Packages.pygame python3Packages.pygame-sdl2 python3Packages.pygame-gui]

{l, ...}: {
  ### Boot config
  config.system.build.installBootLoader = (l.call ../../boot/json {}).install;
}

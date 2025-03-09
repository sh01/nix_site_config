{lib, ...}: {
  hardware.cpu.intel.updateMicrocode = true;
  # Modern (Sandybridge+) intel CPUs use the 'intel_pstate' driver, which
  # doesn't support 'ondemand' governoring. Instead, do this.
  powerManagement.cpuFreqGovernor = lib.mkForce "performance";
}

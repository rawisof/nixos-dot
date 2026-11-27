{
  config,
  pkgs,
  ...
}: {
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      swtpm.enable = true; # для поддержки TPM 2.0 (нужно для Windows 11)
    };
  };
  programs.virt-manager.enable = true;
}

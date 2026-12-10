{
  config,
  pkgs,
  ...
}: {
  programs.noctalia = {
    enable = true;

    systemd.enable = true;
  };
}

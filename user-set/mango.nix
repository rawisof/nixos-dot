{
  config,
  pkgs,
  ...
}: {
  home.file."/etc/mango/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-dot/user-set/config.toml";
}

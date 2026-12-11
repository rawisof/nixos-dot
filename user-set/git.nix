{
  config,
  pkgs,
  lib,
  ...
}: {
  programs.git = {
    enable = true;
    settings = {
      include.path = "~/.gitconfig.local";
      init.defaultBranch = "main";
    };
  };
}

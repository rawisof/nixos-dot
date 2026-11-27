{
  pkgs,
  lib,
  ...
}: {
  programs.ghostty = {
    enable = true;
    settings = {
      theme = "Catppuccin Mocha";
      font-family = "Fantasque Sans Mono";
      font-size = "18";
    };
  };
}

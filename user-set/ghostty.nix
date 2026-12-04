{
  pkgs,
  lib,
  ...
}: {
  programs.ghostty = {
    enable = true;
    settings = {
      font-family = "Iosevka Nerd Font";
      font-size = "18";
    };
  };
}

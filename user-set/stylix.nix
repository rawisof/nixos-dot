{
  pkgs,
  lib,
  ...
}: {
  stylix = {
    enable = true;

    image = ../wall1.png;
    base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

    polarity = "dark";

    autoEnable = true;

    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.iosevka;
        name = "Iosevka Nerd Font";
      };
      sansSerif = {
        package = pkgs.nerd-fonts.iosevka;
        name = "Iosevka Nerd Font";
      };
      sizes = {
        applications = 11;
        terminal = 12;
        desktop = 11;
        popups = 11;
      };
    };

    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
    };

    targets.gtk.enable = true;
    targets.qt.enable = true;
    targets.fuzzel.enable = false;
    targets.ghostty.enable = true;
    targets.helix.enable = true;
    targets.mako.enable = true;
    targets.waybar.enable = true;
    targets.obsidian.enable = true;
  };
}

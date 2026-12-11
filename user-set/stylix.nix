{
  pkgs,
  lib,
  ...
}: {
  stylix = {
    enable = true;

    image = ../wall2.png;
    base16Scheme = "${pkgs.base16-schemes}/share/themes/ayu-dark.yaml";

    polarity = "dark";

    autoEnable = true;

    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.hack; # или caskaydia-cove, hack, victor-mono, maple-mono
        name = "FiraCode Nerd Font";
      };
      sansSerif = {
        package = pkgs.ibm-plex; # или pkgs.ibm-plex, pkgs.source-sans-pro
        name = "Inter";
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
    targets.rofi.enable = false;
    targets.librewolf.enable = false;
    targets.qt.enable = true;
    targets.ghostty.enable = true;
    targets.helix.enable = true;
    targets.mako.enable = true;
    targets.obsidian.enable = true;
  };
}

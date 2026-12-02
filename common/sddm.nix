{
  config,
  pkgs,
  ...
}: let
  cursorPkg = pkgs.catppuccin-cursors.mochaMauve;
  cursorTheme = "catppuccin-mocha-mauve-cursors";
  cursorSize = 24;
in {
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "catppuccin-mocha-mauve";
    settings = {
      General = {
        InputMethod = "";
        CursorTheme = cursorTheme;
      };
    };
  };

  environment.systemPackages = with pkgs; [
    cursorPkg
    (catppuccin-sddm.override {
      flavor = "mocha";
      accent = "mauve";
    })
  ];

  environment.sessionVariables = {
    XCURSOR_THEME = cursorTheme;
    XCURSOR_SIZE = toString cursorSize;
    HYPRCURSOR_THEME = cursorTheme;
    HYPRCURSOR_SIZE = toString cursorSize;
  };
}

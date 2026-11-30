{
  pkgs,
  lib,
  ...
}: {
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "Iosevka Nerd Font:size=14";
        lines = 10;
        width = 45;
        horizontal-pad = 16;
        vertical-pad = 12;
        inner-pad = 8;
        auto-select = true;
        icons = true;
        icon-theme = "Papirus";
      };
      colors = {
        background = "1e1e2ef2"; # Catppuccin Base (слегка прозрачный, ~95%)
        text = "cdd6f4ff"; # Catppuccin Text (яркий основной текст)
        prompt = "cba6f7ff"; # Catppuccin Mauve (значок приглашения >)
        input = "ffffffff"; # Чистый белый для вводимого запроса
        match = "89b4faff"; # Catppuccin Blue (подсветка совпадений в списке)
        selection = "cba6f7ff"; # Catppuccin Mauve (яркий блок выбранного пункта)
        selection-text = "11111bff"; # Catppuccin Crust (контрастный тёмный текст)
        selection-match = "1e1e2eff"; # Catppuccin Base (совпадение внутри выбранного блока)
        border = "74c7ecff"; # Catppuccin Sapphire (чёткая акцентная рамка)
      };
      border = {
        radius = 0;
        width = 2;
      };
    };
  };
}

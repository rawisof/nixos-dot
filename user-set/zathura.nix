{
  config,
  pkgs,
  ...
}: {
  programs.zathura = {
    enable = true;

    # Быстрый рендерер MuPDF + поддержка DjVu и комиксов
    package = pkgs.zathura.override {
      plugins = with pkgs.zathuraPkgs; [
        zathura_pdf_mupdf
        zathura_djvu
        zathura_cb
      ];
    };

    options = {
      # Интерфейс и поведение (цвета и шрифт подтянет Stylix)
      guioptions = ""; # Минимализм: без полос прокрутки и нижней панели по умолчанию
      selection-clipboard = "clipboard"; # Выделение текста сразу копируется в буфер обмена
      window-title-basename = true;
      statusbar-home-tilde = true;
      scroll-step = 60;
      zoom-step = 10;

      # Умный темный режим страниц (цвета возьмет из Ayu Dark в Stylix)
      recolor = true;
      recolor-keephue = true; # Сохраняет оригинальные цвета картинок и графиков
    };

    # Удобные горячие клавиши (Vim-style)
    mappings = {
      "<C-i>" = "recolor"; # Переключить темную/светлую страницу на лету
      "D" = "toggle_page_mode"; # Режим 1 или 2 страницы рядом
      "r" = "reload";
      "R" = "rotate";
      "K" = "zoom in";
      "J" = "zoom out";
      "i" = "adjust_window best-fit";
      "W" = "adjust_window width";
    };
  };
}

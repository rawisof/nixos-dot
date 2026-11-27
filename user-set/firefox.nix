{ config, pkgs, ... }:

{
  programs.firefox = {
    enable = true;

    profiles.default = {
      isDefault = true;

      # Включаем поддержку пользовательских CSS и убираем лишнюю мишуру в about:config
      settings = {
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "browser.tabs.inTitlebar" = 0; # Убираем системные кнопки окна (в Niri они не нужны)
        "browser.uidensity" = 1;       # Компактный режим интерфейса
        "svg.context-properties.content.enabled" = true;
        "widget.gtk.rounded-bottom-corners.enabled" = false;
      };

      # Жёсткий блочный UI в стиле dmenu + Catppuccin Mocha
      userChrome = ''
        :root {
          --crust:    #11111b;
          --mantle:   #181825;
          --base:     #1e1e2e;
          --surface0: #313244;
          --surface1: #45475a;
          --text:     #cdd6f4;
          --subtext0: #a6adc8;
          --mauve:    #cba6f7;
          --blue:     #89b4fa;
          --sapphire: #74c7ec;
          --red:      #f38ba8;

          /* Переопределяем системные переменные Firefox */
          --toolbar-bgcolor: var(--crust) !important;
          --toolbar-color: var(--text) !important;
          --lwt-accent-color: var(--crust) !important;
          --lwt-text-color: var(--text) !important;
          --toolbar-field-background-color: var(--surface0) !important;
          --toolbar-field-color: var(--text) !important;
          --toolbar-field-focus-background-color: var(--base) !important;
          --toolbar-field-focus-color: var(--text) !important;
          --arrowpanel-background: var(--base) !important;
          --arrowpanel-color: var(--text) !important;
          --arrowpanel-border-color: var(--surface1) !important;

          /* Глобальный сброс скруглений */
          --tab-border-radius: 0px !important;
          --toolbarbutton-border-radius: 0px !important;
          --arrowpanel-border-radius: 0px !important;
        }

        /* Убираем все скругления и тени у всех элементов интерфейса */
        * {
          border-radius: 0px !important;
          box-shadow: none !important;
          font-family: "JetBrains Mono", monospace !important;
        }

        /* Верхняя панель и фон за вкладками */
        #navigator-toolbox,
        #TabsToolbar,
        #nav-bar,
        #PersonalToolbar {
          background-color: var(--crust) !important;
          border: none !important;
        }

        /* Скрываем пустые распорки (spacers) по бокам от вкладок */
        .titlebar-spacer {
          display: none !important;
        }

        /* Вкладки в виде чётких прямоугольных блоков встык */
        .tabbrowser-tab {
          padding: 0px !important;
          margin-right: 2px !important;
        }

        .tab-background {
          background-color: var(--surface0) !important;
          margin: 0px !important;
          border: none !important;
        }

        .tabbrowser-tab .tab-label {
          color: var(--subtext0) !important;
          font-size: 12px !important;
        }

        /* Активная вкладка: яркий акцентный блок Mauve с тёмным текстом (как в Waybar) */
        .tabbrowser-tab[selected="true"] .tab-background {
          background-color: var(--mauve) !important;
        }

        .tabbrowser-tab[selected="true"] .tab-label {
          color: var(--crust) !important;
          font-weight: bold !important;
        }

        .tabbrowser-tab[selected="true"] .tab-close-button {
          fill: var(--crust) !important;
        }

        /* Наведение на неактивную вкладку */
        .tabbrowser-tab:hover:not([selected="true"]) .tab-background {
          background-color: var(--surface1) !important;
        }

        /* Адресная строка (URL Bar): прямоугольный блок без рамок */
        #urlbar-background {
          background-color: var(--surface0) !important;
          border: 1px solid var(--surface1) !important;
        }

        #urlbar[focused="true"] #urlbar-background {
          background-color: var(--base) !important;
          border: 1px solid var(--sapphire) !important;
        }

        #urlbar-input {
          color: var(--text) !important;
          font-size: 12px !important;
        }

        /* Выпадающий список автодополнения URL */
        .urlbarView {
          background-color: var(--base) !important;
          border: 1px solid var(--sapphire) !important;
        }

        .urlbarView-row[selected] {
          background-color: var(--blue) !important;
          color: var(--crust) !important;
        }

        /* Кнопки панели навигации и кнопка новой вкладки */
        toolbarbutton.toolbarbutton-1 > .toolbarbutton-icon,
        #tabs-newtab-button {
          background-color: transparent !important;
          fill: var(--text) !important;
        }

        toolbarbutton.toolbarbutton-1:hover > .toolbarbutton-icon,
        #tabs-newtab-button:hover {
          background-color: var(--surface1) !important;
        }

        /* Панель закладок */
        #PersonalToolbar {
          background-color: var(--mantle) !important;
          border-top: 1px solid var(--surface0) !important;
          padding: 2px 4px !important;
        }

        toolbarbutton.bookmark-item {
          background-color: var(--surface0) !important;
          color: var(--text) !important;
          margin-right: 4px !important;
          padding: 2px 6px !important;
        }

        toolbarbutton.bookmark-item:hover {
          background-color: var(--sapphire) !important;
          color: var(--crust) !important;
        }
      '';

      # Тёмный фон новых вкладок (about:newtab / about:blank), чтобы не слепило белым
      userContent = ''
        @-moz-document url("about:newtab"), url("about:home"), url("about:blank") {
          body {
            background-color: #1e1e2e !important;
            color: #cdd6f4 !important;
          }
        }
      '';
    };
  };
}


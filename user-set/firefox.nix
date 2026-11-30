{ config, pkgs, lib, ... }:

let
  # Палитра Catppuccin Mocha
  mocha = {
    rosewater = "#f5e0dc";
    flamingo  = "#f2cdcd";
    pink      = "#f5c2e7";
    mauve     = "#cba6f7";
    red       = "#f38ba8";
    maroon    = "#eba0ac";
    peach     = "#fab387";
    yellow    = "#f9e2af";
    green     = "#a6e3a1";
    teal      = "#94e2d5";
    sky       = "#89dceb";
    sapphire  = "#74c7ec";
    blue      = "#89b4fa";
    lavender  = "#b4befe";
    text      = "#cdd6f4";
    subtext1  = "#bac2de";
    subtext0  = "#a6adc8";
    overlay2  = "#9399b2";
    overlay1  = "#7f849c";
    overlay0  = "#6c7086";
    surface2  = "#585b70";
    surface1  = "#45475a";
    surface0  = "#313244";
    base      = "#1e1e2e";
    mantle    = "#181825";
    crust     = "#11111b";
  };
in
{
  programs.librewolf = {
    enable = true;

    # По умолчанию profile — "default" (проверьте имя своего профиля в ~/.librewolf/profiles.ini)
    profiles.default = {
      id = 0;
      isDefault = true;

      # Настройки, которые Home Manager запишет в user.js профиля
      settings = {
        # Обязательно для работы userChrome.css и userContent.css
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "svg.context-properties.content.enabled" = true;

        # Принудительная тёмная тема интерфейса без влияния на web-контент (RFP сохраняется)
        "ui.systemUsesDarkTheme" = 1;
        "browser.theme.content-theme" = 0;
        "browser.theme.toolbar-theme" = 0;

        # UX: компактный интерфейс и чистая новая вкладка
        "browser.compactmode.show" = true;
        "browser.uidensity" = 1;
        "browser.tabs.inTitlebar" = 1;
        "browser.newtabpage.activity-stream.showSearch" = false;
        "browser.newtabpage.activity-stream.feeds.topsites" = false;
        "browser.newtabpage.activity-stream.showSponsored" = false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;

        # UX: плавный скролл (в духе Smoothfox)
        "general.smoothScroll" = true;
        "general.smoothScroll.msdPhysics.enabled" = true;
        "general.smoothScroll.msdPhysics.continuousMotionMaxDeltaMS" = 12;
        "general.smoothScroll.msdPhysics.motionBeginSpringConstant" = 600;
        "general.smoothScroll.msdPhysics.regularSpringConstant" = 650;
        "general.smoothScroll.msdPhysics.slowdownMinDeltaMS" = 25;
        "general.smoothScroll.msdPhysics.slowdownSpringConstant" = 250;
        "mousewheel.default.delta_multiplier_y" = 275;
      };

      # Стили самого интерфейса браузера (панели, вкладки, адресная строка, меню)
      userChrome = ''
        :root {
          --ctp-base: ${mocha.base};
          --ctp-mantle: ${mocha.mantle};
          --ctp-crust: ${mocha.crust};
          --ctp-surface0: ${mocha.surface0};
          --ctp-surface1: ${mocha.surface1};
          --ctp-surface2: ${mocha.surface2};
          --ctp-text: ${mocha.text};
          --ctp-subtext0: ${mocha.subtext0};
          --ctp-overlay0: ${mocha.overlay0};
          --ctp-accent: ${mocha.mauve};
          --ctp-blue: ${mocha.blue};
          --ctp-red: ${mocha.red};

          --toolbar-bgcolor: var(--ctp-base) !important;
          --toolbar-color: var(--ctp-text) !important;
          --toolbar-field-background-color: var(--ctp-mantle) !important;
          --toolbar-field-color: var(--ctp-text) !important;
          --toolbar-field-border-color: var(--ctp-surface0) !important;
          --toolbar-field-focus-background-color: var(--ctp-crust) !important;
          --toolbar-field-focus-border-color: var(--ctp-accent) !important;
          --lwt-accent-color: var(--ctp-crust) !important;
          --lwt-text-color: var(--ctp-text) !important;
          --lwt-selected-tab-background-color: var(--ctp-base) !important;
          --tab-selected-bgcolor: var(--ctp-base) !important;
          --tab-selected-textcolor: var(--ctp-text) !important;
          --arrowpanel-background: var(--ctp-mantle) !important;
          --arrowpanel-color: var(--ctp-text) !important;
          --arrowpanel-border-color: var(--ctp-surface0) !important;
          --panel-item-hover-bgcolor: var(--ctp-surface0) !important;
          --panel-item-active-bgcolor: var(--ctp-surface1) !important;
          --sidebar-background-color: var(--ctp-mantle) !important;
          --sidebar-text-color: var(--ctp-text) !important;
          --sidebar-border-color: var(--ctp-surface0) !important;
          --chrome-content-separator-color: var(--ctp-surface0) !important;
          --focus-outline-color: var(--ctp-accent) !important;
        }

        /* Верхняя панель и фон вкладок */
        #navigator-toolbox {
          background-color: var(--ctp-crust) !important;
          border-bottom: 1px solid var(--ctp-surface0) !important;
        }

        /* Вкладки: скругление, контраст активной вкладки и акцентная полоска */
        .tabbrowser-tab .tab-background {
          border-radius: 8px !important;
          margin-block: 3px !important;
          transition: background-color 150ms ease !important;
        }

        .tabbrowser-tab:hover:not([selected]) .tab-background {
          background-color: var(--ctp-surface0) !important;
        }

        .tabbrowser-tab[selected] .tab-background {
          background-color: var(--ctp-base) !important;
          outline: 1px solid var(--ctp-surface1) !important;
          box-shadow: inset 0 2px 0 0 var(--ctp-accent) !important;
        }

        .tabbrowser-tab[selected] .tab-label {
          color: var(--ctp-accent) !important;
          font-weight: 600 !important;
        }

        /* Адресная строка (URLbar) */
        #urlbar-background {
          background-color: var(--ctp-mantle) !important;
          border: 1px solid var(--ctp-surface0) !important;
          border-radius: 8px !important;
        }

        #urlbar[focused="true"] > #urlbar-background {
          background-color: var(--ctp-crust) !important;
          border-color: var(--ctp-accent) !important;
          box-shadow: 0 0 0 1px var(--ctp-accent) !important;
        }

        #urlbar-results .urlbarView-row[selected] {
          background-color: var(--ctp-surface0) !important;
          color: var(--ctp-text) !important;
          border-radius: 6px !important;
        }

        /* Контекстные меню */
        menupopup {
          --panel-background: var(--ctp-mantle) !important;
          --panel-color: var(--ctp-text) !important;
          --panel-border-color: var(--ctp-surface0) !important;
          --menuitem-hover-background-color: var(--ctp-surface0) !important;
        }

        /* Панель закладок */
        #PersonalToolbar {
          background-color: var(--ctp-base) !important;
          color: var(--ctp-subtext0) !important;
        }

        /* Индикатор приватности / защиты */
        #tracking-protection-icon-container[hasException] #tracking-protection-icon {
          fill: var(--ctp-red) !important;
        }
      '';

      # Стили внутренних страниц LibreWolf (Новая вкладка, Настройки, about:config)
      userContent = ''
        @-moz-document url("about:newtab"), url("about:home"), url("about:privatebrowsing") {
          body {
            background-color: ${mocha.base} !important;
            color: ${mocha.text} !important;
            --newtab-background-color: ${mocha.base} !important;
            --newtab-background-color-secondary: ${mocha.mantle} !important;
            --newtab-text-primary-color: ${mocha.text} !important;
            --newtab-text-secondary-color: ${mocha.subtext0} !important;
            --newtab-primary-action-background: ${mocha.mauve} !important;
          }
        }

        @-moz-document url-prefix("about:preferences"), url-prefix("about:config"), url-prefix("about:addons") {
          :root {
            --in-content-page-background: ${mocha.base} !important;
            --in-content-page-color: ${mocha.text} !important;
            --in-content-box-background: ${mocha.mantle} !important;
            --in-content-box-border-color: ${mocha.surface0} !important;
            --in-content-button-background: ${mocha.surface0} !important;
            --in-content-button-background-hover: ${mocha.surface1} !important;
            --in-content-primary-button-background: ${mocha.mauve} !important;
            --in-content-primary-button-text-color: ${mocha.crust} !important;
            --in-content-accent-color: ${mocha.mauve} !important;
            --in-content-table-background: ${mocha.mantle} !important;
          }
        }
      '';
    };
  };
}
{
  config,
  pkgs,
  lib,
  ...
}: let
  # Официальная палитра Ayu Dark
  ayu = {
    bg = "#0b0e14"; # Основной фон (бывший base)
    mantle = "#080a0e"; # Самый темный фон для панели вкладок (бывший crust)
    panel = "#0f131a"; # Фон выпадающих меню и полей ввода (бывший mantle)
    surface0 = "#131721"; # Выделение / hover (бывший surface0)
    surface1 = "#1c222e"; # Границы и активные элементы (бывший surface1)
    surface2 = "#272e3d"; # Второстепенные границы
    text = "#bfbdb6"; # Основной текст
    subtext0 = "#acb6bf"; # Второстепенный текст
    overlay0 = "#565b66"; # Приглушенный текст / иконки
    accent = "#ffb454"; # Фирменный оранжевый Ayu (главный акцент)
    blue = "#59c2ff"; # Голубой
    red = "#f07178"; # Кораллово-красный (ошибки / исключения защиты)
    green = "#aad94c"; # Зеленый
  };
in {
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
          --ayu-bg: ${ayu.bg};
          --ayu-mantle: ${ayu.mantle};
          --ayu-panel: ${ayu.panel};
          --ayu-surface0: ${ayu.surface0};
          --ayu-surface1: ${ayu.surface1};
          --ayu-surface2: ${ayu.surface2};
          --ayu-text: ${ayu.text};
          --ayu-subtext0: ${ayu.subtext0};
          --ayu-overlay0: ${ayu.overlay0};
          --ayu-accent: ${ayu.accent};
          --ayu-blue: ${ayu.blue};
          --ayu-red: ${ayu.red};

          --toolbar-bgcolor: var(--ayu-bg) !important;
          --toolbar-color: var(--ayu-text) !important;
          --toolbar-field-background-color: var(--ayu-panel) !important;
          --toolbar-field-color: var(--ayu-text) !important;
          --toolbar-field-border-color: var(--ayu-surface1) !important;
          --toolbar-field-focus-background-color: var(--ayu-mantle) !important;
          --toolbar-field-focus-border-color: var(--ayu-accent) !important;
          --lwt-accent-color: var(--ayu-mantle) !important;
          --lwt-text-color: var(--ayu-text) !important;
          --lwt-selected-tab-background-color: var(--ayu-bg) !important;
          --tab-selected-bgcolor: var(--ayu-bg) !important;
          --tab-selected-textcolor: var(--ayu-text) !important;
          --arrowpanel-background: var(--ayu-panel) !important;
          --arrowpanel-color: var(--ayu-text) !important;
          --arrowpanel-border-color: var(--ayu-surface1) !important;
          --panel-item-hover-bgcolor: var(--ayu-surface0) !important;
          --panel-item-active-bgcolor: var(--ayu-surface1) !important;
          --sidebar-background-color: var(--ayu-panel) !important;
          --sidebar-text-color: var(--ayu-text) !important;
          --sidebar-border-color: var(--ayu-surface1) !important;
          --chrome-content-separator-color: var(--ayu-surface0) !important;
          --focus-outline-color: var(--ayu-accent) !important;
        }

        /* Верхняя панель и фон вкладок */
        #navigator-toolbox {
          background-color: var(--ayu-mantle) !important;
          border-bottom: 1px solid var(--ayu-surface0) !important;
        }

        /* Вкладки: скругление, контраст активной вкладки и оранжевая акцентная полоска */
        .tabbrowser-tab .tab-background {
          border-radius: 8px !important;
          margin-block: 3px !important;
          transition: background-color 150ms ease !important;
        }

        .tabbrowser-tab:hover:not([selected]) .tab-background {
          background-color: var(--ayu-surface0) !important;
        }

        .tabbrowser-tab[selected] .tab-background {
          background-color: var(--ayu-bg) !important;
          outline: 1px solid var(--ayu-surface1) !important;
          box-shadow: inset 0 2px 0 0 var(--ayu-accent) !important;
        }

        .tabbrowser-tab[selected] .tab-label {
          color: var(--ayu-accent) !important;
          font-weight: 600 !important;
        }

        /* Адресная строка (URLbar) */
        #urlbar-background {
          background-color: var(--ayu-panel) !important;
          border: 1px solid var(--ayu-surface1) !important;
          border-radius: 8px !important;
        }

        #urlbar[focused="true"] > #urlbar-background {
          background-color: var(--ayu-mantle) !important;
          border-color: var(--ayu-accent) !important;
          box-shadow: 0 0 0 1px var(--ayu-accent) !important;
        }

        #urlbar-results .urlbarView-row[selected] {
          background-color: var(--ayu-surface0) !important;
          color: var(--ayu-text) !important;
          border-radius: 6px !important;
        }

        /* Контекстные меню */
        menupopup {
          --panel-background: var(--ayu-panel) !important;
          --panel-color: var(--ayu-text) !important;
          --panel-border-color: var(--ayu-surface1) !important;
          --menuitem-hover-background-color: var(--ayu-surface0) !important;
        }

        /* Панель закладок */
        #PersonalToolbar {
          background-color: var(--ayu-bg) !important;
          color: var(--ayu-subtext0) !important;
        }

        /* Индикатор приватности / защиты */
        #tracking-protection-icon-container[hasException] #tracking-protection-icon {
          fill: var(--ayu-red) !important;
        }
      '';

      # Стили внутренних страниц LibreWolf (Новая вкладка, Настройки, about:config)
      userContent = ''
        @-moz-document url("about:newtab"), url("about:home"), url("about:privatebrowsing") {
          body {
            background-color: ${ayu.bg} !important;
            color: ${ayu.text} !important;
            --newtab-background-color: ${ayu.bg} !important;
            --newtab-background-color-secondary: ${ayu.panel} !important;
            --newtab-text-primary-color: ${ayu.text} !important;
            --newtab-text-secondary-color: ${ayu.subtext0} !important;
            --newtab-primary-action-background: ${ayu.accent} !important;
          }
        }

        @-moz-document url-prefix("about:preferences"), url-prefix("about:config"), url-prefix("about:addons") {
          :root {
            --in-content-page-background: ${ayu.bg} !important;
            --in-content-page-color: ${ayu.text} !important;
            --in-content-box-background: ${ayu.panel} !important;
            --in-content-box-border-color: ${ayu.surface1} !important;
            --in-content-button-background: ${ayu.surface0} !important;
            --in-content-button-background-hover: ${ayu.surface1} !important;
            --in-content-primary-button-background: ${ayu.accent} !important;
            --in-content-primary-button-text-color: ${ayu.mantle} !important;
            --in-content-accent-color: ${ayu.accent} !important;
            --in-content-table-background: ${ayu.panel} !important;
          }
        }
      '';
    };
  };
}

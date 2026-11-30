{
  config,
  pkgs,
  ...
}: {
  home.packages = [pkgs.wlogout];

  programs.waybar = {
    enable = true;

    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 22;
        spacing = 0;

        modules-left = ["niri/workspaces" "niri/window"];
        modules-center = [];
        modules-right = ["niri/language" "network" "pulseaudio" "battery" "clock" "tray"];

        "niri/workspaces" = {
          format = "{index}";
          all-outputs = false;
          current-only = false;
        };

        "niri/window" = {
          format = " {title}";
          max-length = 55;
          separate-outputs = true;
        };

        "niri/language" = {
          format = " kbd: {short} ";
        };

        network = {
          format-wifi = " net: {essid} ";
          format-ethernet = " net: eth ";
          format-disconnected = " net: down ";
          tooltip = false;
        };

        pulseaudio = {
          format = " vol: {volume}% ";
          format-muted = " vol: mute ";
          tooltip = false;
        };

        battery = {
          format = " bat: {capacity}% ";
          format-charging = " bat: +{capacity}% ";
          tooltip = false;
        };

        clock = {
          format = " {:%Y-%m-%d %H:%M} ";
          tooltip-format = "<tt>{calendar}</tt>";
        };

        tray = {
          icon-size = 14;
          spacing = 6;
        };
      };
    };

    style = ''
      /* Палитра Catppuccin Mocha */
      @define-color crust     #11111b;
      @define-color base      #1e1e2e;
      @define-color surface0  #313244;
      @define-color surface1  #45475a;
      @define-color text      #cdd6f4;
      @define-color subtext0  #a6adc8;
      @define-color red       #f38ba8;
      @define-color peach     #fab387;
      @define-color yellow    #f9e2af;
      @define-color green     #a6e3a1;
      @define-color sapphire  #74c7ec;
      @define-color blue      #89b4fa;
      @define-color mauve     #cba6f7;

      * {
        border: none;
        border-radius: 0;
        font-family: "JetBrains Mono", "Terminus", monospace;
        font-size: 13px;
        font-weight: bold;
        min-height: 0;
      }

      window#waybar {
        background-color: @crust;
        color: @text;
      }

      /* Воркспейсы Niri */
      #workspaces button {
        padding: 0 8px;
        background-color: @surface0;
        color: @subtext0;
      }

      #workspaces button.active,
      #workspaces button.focused {
        background-color: @mauve;
        color: @crust;
      }

      #workspaces button.urgent {
        background-color: @red;
        color: @crust;
      }

      #workspaces button:hover {
        background-color: @surface1;
        color: @text;
        box-shadow: inherit;
        text-shadow: inherit;
      }

      /* Заголовок активного окна */
      #window {
        padding: 0 10px;
        background-color: @crust;
        color: @text;
        font-weight: normal;
      }

      /* Цветные блоки модулей в стиле dwm/dmenu */
      #language {
        padding: 0 6px;
        background-color: @peach;
        color: @crust;
      }

      #network {
        padding: 0 6px;
        background-color: @blue;
        color: @crust;
      }

      #network.disconnected {
        background-color: @red;
        color: @crust;
      }

      #pulseaudio {
        padding: 0 6px;
        background-color: @yellow;
        color: @crust;
      }

      #pulseaudio.muted {
        background-color: @surface1;
        color: @subtext0;
      }

      #battery {
        padding: 0 6px;
        background-color: @green;
        color: @crust;
      }

      #battery.warning:not(.charging) {
        background-color: @peach;
        color: @crust;
      }

      #battery.critical:not(.charging) {
        background-color: @red;
        color: @crust;
      }

      #clock {
        padding: 0 8px;
        background-color: @sapphire;
        color: @crust;
      }

      #tray {
        padding: 0 8px;
        background-color: @base;
      }
    '';
  };
}

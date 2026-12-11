{
  config,
  pkgs,
  lib,
  ...
}: let
  # Официальная палитра Ayu Dark
  c = {
    bg = "0b0e14";
    surface = "131721";
    overlay = "565b66";
    subtext = "acb6bf";
    text = "bfbdb6";

    orange = "ffb454";
    yellow = "e6b450";
    peach = "ff8f40";
    green = "aad94c";
    teal = "95e6cb";
    sky = "73b8ff";
    blue = "59c2ff";
    purple = "d2a6ff";
    red = "f07178";
    magenta = "f29668";
  };
in {
  # ---------- Starship ----------

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    settings = lib.mkForce (builtins.fromTOML (builtins.readFile ../config/starship/starship.toml));
  };


  # ---------- Fish ----------
  programs.fish = {
    enable = true;

    shellAbbrs = {
      nrs = "doas nixos-rebuild switch --flake .#nixos-btw";
      nrt = "doas nixos-rebuild test   --flake .#nixos-btw";
      nfu = "nix flake update";

      g = "git";
      gs = "git status -sb";
      ga = "git add";
      gc = "git commit -m";
      gp = "git push";
      gl = "git log --oneline -n 15";

      p = "podman";
      pc = "podman compose";
    };

    functions = {
      ".." = "cd ..";
      "..." = "cd ../..";
      cat = "bat --style=plain --paging=never $argv";
      # Функция fish_prompt удалена, так как теперь за промпт отвечает Starship
    };

    plugins = with pkgs.fishPlugins; [
      {
        name = "done";
        src = done;
      }
      {
        name = "fzf-fish";
        src = fzf-fish;
      }
      {
        name = "forgit";
        src = forgit;
      }
      {
        name = "grc";
        src = grc;
      }
    ];

    interactiveShellInit = ''
      set -g fish_greeting ""

      # ── Подсветка синтаксиса (Ayu Dark style) ──
      set -g fish_color_normal          ${c.text}
      set -g fish_color_command         ${c.orange}
      set -g fish_color_param           ${c.text}
      set -g fish_color_keyword         ${c.peach}
      set -g fish_color_quote           ${c.green}
      set -g fish_color_redirection     ${c.teal}
      set -g fish_color_end             ${c.peach}
      set -g fish_color_comment         ${c.overlay}
      set -g fish_color_error           ${c.red}
      set -g fish_color_selection       --background=${c.surface}
      set -g fish_color_search_match    --background=${c.surface}
      set -g fish_color_operator        ${c.peach}
      set -g fish_color_escape          ${c.teal}
      set -g fish_color_autosuggestion  ${c.overlay}
      set -g fish_color_cancel          ${c.red}

      # ── pager ──
      set -g fish_pager_color_progress      ${c.overlay}
      set -g fish_pager_color_prefix        ${c.orange}
      set -g fish_pager_color_completion    ${c.text}
      set -g fish_pager_color_description   ${c.overlay}

      # ── zoxide ──
      if command -q zoxide
        zoxide init fish | source
      end
    '';
  };

  programs.eza = {
    enable = true;
    enableFishIntegration = true;
    icons = "auto";
    git = true;
    extraOptions = ["--group-directories-first"];
  };

  home.packages = with pkgs; [
    fzf
    grc
  ];

  home.sessionVariables = {
    MANPAGER = "bat -pl man";
    BAT_THEME = "ayu-dark";
  };
}

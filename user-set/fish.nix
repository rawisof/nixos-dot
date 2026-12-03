# ~/.config/home-manager/fish.nix  (или подключить как модуль)
{
  config,
  pkgs,
  lib,
  ...
}: let
  c = {
    rosewater = "f5e0dc";
    flamingo = "f2cdcd";
    pink = "f5c2e7";
    mauve = "cba6f7";
    red = "f38ba8";
    maroon = "eba0ac";
    peach = "fab387";
    yellow = "f9e2af";
    green = "a6e3a1";
    teal = "94e2d5";
    sky = "89dceb";
    sapphire = "74c7ec";
    blue = "89b4fa";
    lavender = "b4befe";
    text = "cdd6f4";
    subtext1 = "bac2de";
    subtext0 = "a6adc8";
    overlay2 = "9399b2";
    overlay1 = "7f849c";
    overlay0 = "6c7086";
    surface2 = "585b70";
    surface1 = "45475a";
    surface0 = "313244";
    base = "1e1e2e";
    mantle = "181825";
    crust = "11111b";
  };
in {
  # ---------- Fish ----------
  programs.fish = {
    enable = true;

    shellAbbrs = {
      # NixOS
      nrs = "doas nixos-rebuild switch --flake .#nixos-btw";
      nrt = "doas nixos-rebuild test   --flake .#nixos-btw";
      nfu = "nix flake update";

      # Git
      g = "git";
      gs = "git status -sb";
      ga = "git add";
      gc = "git commit -m";
      gp = "git push";
      gl = "git log --oneline -n 15";

      # Podman
      p = "podman";
      pc = "podman compose";
    };

    functions = {
      ".." = "cd ..";
      "..." = "cd ../..";
      cat = "bat --style=plain --paging=never $argv";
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
        name = "hydro";
        src = hydro;
      }
      {
        name = "grc";
        src = grc;
      }
    ];

    interactiveShellInit = ''
      set -g fish_greeting ""

      # Catppuccin Mocha — подсветка синтаксиса
      set -g fish_color_normal          ${c.text}
      set -g fish_color_command         ${c.blue}
      set -g fish_color_param           ${c.flamingo}
      set -g fish_color_keyword         ${c.mauve}
      set -g fish_color_quote           ${c.green}
      set -g fish_color_redirection     ${c.pink}
      set -g fish_color_end             ${c.peach}
      set -g fish_color_comment         ${c.overlay0}
      set -g fish_color_error           ${c.red}
      set -g fish_color_selection       --background=${c.surface0}
      set -g fish_color_search_match    --background=${c.surface0}
      set -g fish_color_operator        ${c.pink}
      set -g fish_color_escape          ${c.maroon}
      set -g fish_color_autosuggestion  ${c.overlay0}
      set -g fish_color_cancel          ${c.red}

      # pager (Tab-автодополнение)
      set -g fish_pager_color_progress      ${c.overlay0}
      set -g fish_pager_color_prefix        ${c.pink}
      set -g fish_pager_color_completion    ${c.text}
      set -g fish_pager_color_description   ${c.overlay0}

      # Hydro prompt — Catppuccin Mocha
      set -g hydro_color_pwd        ${c.blue}
      set -g hydro_color_git        ${c.mauve}
      set -g hydro_color_error      ${c.red}
      set -g hydro_color_prompt     ${c.green}
      set -g hydro_color_duration   ${c.yellow}
      set -g hydro_symbol_prompt    "❯"
      set -g hydro_symbol_git_dirty "*"
      set -g hydro_symbol_git_ahead "↑"
      set -g hydro_symbol_git_behind "↓"
      set -g hydro_multiline        false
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
    bsdmainutils # нужен `col` для MANPAGER
  ];

  # ---------- env ----------
  home.sessionVariables = {
    MANPAGER = "sh -c 'col -bx | bat -l man -p'";
  };
}

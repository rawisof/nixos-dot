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

      # ───────── Powerline-промпт Catppuccin Mocha (triangular) ─────────
      # Требует Nerd Font. Глифы заданы через printf-escape, чтобы
      # никогда не терялись при копировании.
      fish_prompt = ''
        set -l last_status $status
        set -l tri   (printf '\ue0b0')   # ▶ разделитель / правый край
        set -l cap_l (printf '\ue0b2')   # ◀ левый край
        set -l nixos (printf '\uf313')   #  логотип NixOS

        # ── NixOS logo (mauve) ──
        set_color -b normal; set_color $c_mauve
        printf '%s' $cap_l
        set_color -b $c_mauve; set_color $c_crust
        printf ' %s ' $nixos
        set -l bg_last $c_mauve

        # ── Path (blue) ──
        set_color -b $c_blue; set_color $bg_last
        printf '%s' $tri
        set_color $c_crust
        printf ' %s ' (prompt_pwd)
        set -l bg_last $c_blue

        # ── Git (mauve) ──
        if git rev-parse --is-inside-work-tree &>/dev/null
          set -l branch (git branch --show-current 2>/dev/null)
          test -z "$branch"; and set branch (git rev-parse --short HEAD 2>/dev/null)
          set -l dirty  (git status --porcelain 2>/dev/null | head -n1)
          set -l ahead  (git rev-list --count '@{u}..HEAD' 2>/dev/null; or echo 0)
          set -l behind (git rev-list --count 'HEAD..@{u}' 2>/dev/null; or echo 0)

          set_color -b $c_mauve; set_color $bg_last
          printf '%s' $tri
          set_color $c_crust
          printf ' %s' $branch
          test -n "$dirty"; and printf ' ✚'
          test "$ahead"  -gt 0 2>/dev/null; and printf ' ⇡%s' $ahead
          test "$behind" -gt 0 2>/dev/null; and printf ' ⇣%s' $behind
          printf ' '
          set bg_last $c_mauve
        end

        # ── Duration (>2 c, yellow) ──
        if set -q CMD_DURATION; and test $CMD_DURATION -gt 2000
          set -l d (math -s 1 "$CMD_DURATION / 1000")
          set_color -b $c_yellow; set_color $bg_last
          printf '%s' $tri
          set_color $c_crust
          printf ' %ss ' $d
          set bg_last $c_yellow
        end

        # ── Language (auto-detect) ──
        set -l lang_name ""
        set -l lang_color $c_teal
        if test -f Cargo.toml
          set lang_name "rs";  set lang_color $c_peach
        else if test -f go.mod
          set lang_name "go";  set lang_color $c_sky
        else if test -f pyproject.toml; or test -f requirements.txt; or test -f setup.py; or test -f Pipfile
          set lang_name "py";  set lang_color $c_yellow
        else if test -f package.json
          set lang_name "js";  set lang_color $c_green
        else if test -f flake.nix; or test -f default.nix; or test -f shell.nix
          set lang_name "nix"; set lang_color $c_mauve
        else if test -f CMakeLists.txt; or test -f Makefile
          set lang_name "c";   set lang_color $c_blue
        else
          # fallback по расширениям
          set -l rs *.rs; set -l go *.go; set -l py *.py; set -l cc *.c
          if   test "$rs[1]" != '*.rs'
            set lang_name "rs";  set lang_color $c_peach
          else if test "$go[1]" != '*.go'
            set lang_name "go";  set lang_color $c_sky
          else if test "$py[1]" != '*.py'
            set lang_name "py";  set lang_color $c_yellow
          else if test "$cc[1]" != '*.c'
            set lang_name "c";   set lang_color $c_blue
          end
        end

        if test -n "$lang_name"
          set_color -b $lang_color; set_color $bg_last
          printf '%s' $tri
          set_color $c_crust
          printf ' %s ' $lang_name
          set bg_last $lang_color
        end

        # ── Правый треугольный край ──
        set_color -b normal; set_color $bg_last
        printf '%s' $tri
        set_color normal
        echo

        # ── Приглашение ──
        set_color $c_green
        test $last_status -ne 0; and set_color $c_red
        printf '➜  '
        set_color normal
      '';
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

      # ── Палитра Catppuccin Mocha как fish-переменные ──
      set -g c_crust   ${c.crust}
      set -g c_base    ${c.base}
      set -g c_surface ${c.surface0}
      set -g c_overlay ${c.overlay0}
      set -g c_text    ${c.text}
      set -g c_subtext ${c.subtext0}
      set -g c_blue    ${c.blue}
      set -g c_mauve   ${c.mauve}
      set -g c_green   ${c.green}
      set -g c_red     ${c.red}
      set -g c_yellow  ${c.yellow}
      set -g c_peach   ${c.peach}
      set -g c_teal    ${c.teal}
      set -g c_pink    ${c.pink}
      set -g c_sky     ${c.sky}

      # ── Подсветка синтаксиса ──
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

      # ── pager ──
      set -g fish_pager_color_progress      ${c.overlay0}
      set -g fish_pager_color_prefix        ${c.pink}
      set -g fish_pager_color_completion    ${c.text}
      set -g fish_pager_color_description   ${c.overlay0}

      # ── zoxide — вручную (HM-автоинтеграция не грузится) ──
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
  };
}

{
  config,
  pkgs,
  ...
}: {
  programs.tmux = {
    enable = true;
    mouse = true;
    baseIndex = 1;
    escapeTime = 0;
    terminal = "tmux-256color";
    keyMode = "vi";

    extraConfig = ''
      # Цвета Catppuccin Mocha
      crust="#11111b"
      base="#1e1e2e"
      surface0="#313244"
      surface1="#45475a"
      text="#cdd6f4"
      subtext0="#a6adc8"
      mauve="#cba6f7"
      blue="#89b4fa"
      sapphire="#74c7ec"
      green="#a6e3a1"
      peach="#fab387"

      # Поддержка TrueColor для Ghostty / Niri
      set -ag terminal-overrides ",xterm-256color:RGB,xterm-ghostty:RGB"

       set -g default-shell ${pkgs.fish}/bin/fish
       set -g default-command ${pkgs.fish}/bin/fish

      # Расположение панели сверху и нумерация панелей с 1
      set -g status-position top
      set -g pane-base-index 1
      set -g renumber-windows on

      # Общий фон строки состояния
      set -g status-style "bg=$crust,fg=$text"
      set -g status-justify left

      # Левый блок: имя сессии (меняет цвет при нажатии Prefix)
      set -g status-left-length 40
      set -g status-left "#{?client_prefix,#[bg=$peach#,fg=$crust#,bold],#[bg=$mauve#,fg=$crust#,bold]} #S #[bg=$crust] "

      # Вкладки (окна): раздельные блоки с небольшим зазором
      set -g window-status-separator " "
      set -g window-status-format "#[bg=$surface0,fg=$subtext0] #I:#W "
      set -g window-status-current-format "#[bg=$blue,fg=$crust,bold] #I:#W "

      # Правый блок: директория + время (разделены цветными плашками)
      set -g status-right-length 80
      set -g status-right "#[bg=$green,fg=$crust,bold] #{b:pane_current_path} #[bg=$crust] #[bg=$sapphire,fg=$crust,bold] %H:%M "

      # Рамки разделения панелей (panes) в цветах Mocha
      set -g pane-border-style "fg=$surface1"
      set -g pane-active-border-style "fg=$mauve"

      # Командная строка и сообщения
      set -g message-style "bg=$mauve,fg=$crust,bold"
    '';
  };
}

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
      # Цвета Ayu Dark
      crust="#080a0e"
      base="#0b0e14"
      surface0="#131721"
      surface1="#1c222e"
      text="#bfbdb6"
      subtext0="#acb6bf"
      orange="#ffb454"
      blue="#59c2ff"
      sky="#73b8ff"
      green="#aad94c"
      peach="#ff8f40"

      # Поддержка TrueColor для Ghostty / Niri
      set -ag terminal-overrides ",xterm-256color:RGB,xterm-ghostty:RGB"

      set -g default-shell ${pkgs.fish}/bin/fish
      set -g default-command ${pkgs.fish}/bin/fish

      # Расположение панели сверху и нумерация панелей с 1
      set -g status-position top
      set -g pane-base-index 1
      set -g renumber-windows on

      # Прозрачный фон статус-бара (сливается с фоном терминала)
      set -g status-style "bg=default,fg=$text"
      set -g status-justify left

      # Отступ в 1 строку между баром и промптом
      set -g status 2
      set -g status-format[1] ""

      # Левый блок: имя сессии в виде скругленной «пилюли»
      set -g status-left-length 40
      set -g status-left "#{?client_prefix,#[fg=$peach#,bg=default]#[bg=$peach#,fg=$crust#,bold] #S #[fg=$peach#,bg=default],#[fg=$orange#,bg=default]#[bg=$orange#,fg=$crust#,bold] #S #[fg=$orange#,bg=default]}  "

      # Вкладки (окна): мягкие капсулы без лишнего визуального шума
      set -g window-status-separator " "
      set -g window-status-format "#[fg=$surface0,bg=default]#[bg=$surface0,fg=$subtext0] #I:#W #[fg=$surface0,bg=default]"
      set -g window-status-current-format "#[fg=$blue,bg=default]#[bg=$blue,fg=$crust,bold] #I:#W #[fg=$blue,bg=default]"

      # Правый блок: приглушенные капсулы с яркими текстовыми акцентами
      set -g status-right-length 80
      set -g status-right "#[fg=$surface0,bg=default]#[bg=$surface0,fg=$green]  #{b:pane_current_path} #[fg=$surface0,bg=default] #[fg=$surface0,bg=default]#[bg=$surface0,fg=$sky]  %H:%M #[fg=$surface0,bg=default]"

      # Рамки разделения панелей (panes) в цветах Ayu Dark
      set -g pane-border-style "fg=$surface1"
      set -g pane-active-border-style "fg=$orange"

      # Командная строка и сообщения
      set -g message-style "bg=$orange,fg=$crust,bold"
    '';
  };
}

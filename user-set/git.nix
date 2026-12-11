{
  config,
  pkgs,
  lib,
  ...
}: {
  programs.git = {
    enable = true;
    settings = {
      include.path = "~/.gitconfig.local";
      init.defaultBranch = "main";
      push.autoSetupRemote = true; # git push без -u на первой ветке
      pull.rebase = false; # git pull = merge (проще для старта)
      color.ui = "auto";

      alias = {
        # ----- короткие -----
        st = "status";
        co = "checkout";
        sw = "switch";
        br = "branch";
        ci = "commit";
        cp = "cherry-pick";
        aa = "add --all";

        # ----- красивая история -----
        lg = "log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) %C(white)%s%C(reset) %C(dim white)- %an%C(reset)%C(bold yellow)%d%C(reset)' --all";
        ll = "log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) %C(white)%s%C(reset) %C(dim white)- %an%C(reset)%C(bold yellow)%d%C(reset)' -20";
        last = "log -1 HEAD --stat";

        # ----- разбор истории -----
        hist = "log --oneline --follow --";
        files = "log --stat --oneline";
        pngs = "log --oneline --all -- '*.png'";
        unpushed = "log origin/main..HEAD --oneline";
        staged = "diff --cached";

        # ----- отмена / исправление -----
        unstage = "restore --staged";
        undo = "reset --soft HEAD~1";
        amend = "commit --amend --no-edit";
        wip = "commit -am 'wip'";
      };
    };
  };
}

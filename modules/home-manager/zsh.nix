{
  lib,
  config,
  pkgs,
  commands,
  ...
}:

with lib;

let
  cfg = config.within.zsh;
in
{
  options.within.zsh.enable = mkEnableOption "Enables ZSH Settings";

  config = mkIf cfg.enable {
    home.packages = with pkgs; [
      bat
      ripgrep # grep string telescope
      zsh-powerlevel10k
    ];
    home.sessionPath = [
      "${config.home.homeDirectory}/go/bin"
      "${config.home.homeDirectory}/.npm-global/bin"
      "${config.home.homeDirectory}/.local/bin"
    ];
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    programs.fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    programs.zsh = {
      plugins = [
        {
          name = "fzf-tab";
          src = "${pkgs.zsh-fzf-tab}/share/fzf-tab";
        }
      ];
      enable = true;
      # autosuggestion Configuration Options
      autosuggestion.enable = true;
      autosuggestion.strategy = [
        "history"
        "completion"
      ];
      enableCompletion = true;
      syntaxHighlighting.enable = true;
      oh-my-zsh = {
        enable = true;
        theme = "robbyrussell";
        plugins = [
          "git"
        ];
      };
      history = {
        size = 50000;
        save = 50000;
        path = "${config.xdg.dataHome}/zsh/history";
        append = true;
        expireDuplicatesFirst = true;
        share = true;
      };
      shellAliases = {
        ho = "~";
        gst = "lgtm status";
        gl = "git log --oneline";
        cls = "clear";
        dc = "docker-compose";
        rm = "rm -i";
        k = "kubectl";
        v = "nvim";
        f = "fzf";
        fp = "fzf --preview='bat --color=always {}'";
        fv = "nvim $(fzf -m --preview='bat --color=always {}')";
        gcof = "git fetch && git checkout $(git branch | fzf | sed 's/^..//')";
        lzd = "lazydocker";
        lzg = "lazygit";
        slzd = "sudo lazydocker";
        gamsg = "git add . && git commit -m";
        gp = "git push";
        o = "opencode";
        lg = "lgtm";
        gpr = "git pull origin";
        risk = "lgtm risk --base origin/main";
        ssh = "ghostty +ssh --";
        claude-work = "CLAUDE_CONFIG_DIR=$HOME/.claude-work claude";
      } // lib.optionalAttrs config.programs.jujutsu.enable {
        j = "jj";
        jl = "jj log";
        js = "jj status";
        jd = "jj diff";
        jn = "jj new";
        jp = "jj git push";
        jf = "jj git fetch";
      };
      initContent = ''
         eval "$(direnv hook zsh)"
         export MANPAGER="nvim +Man!"
         bindkey -v
         bindkey '^F' autosuggest-accept
        gpup() {
          local branch=$(git rev-parse --abbrev-ref HEAD)
          git push --set-upstream origin "$branch"
        }

        book() {
              local file
              file=$(find ~/Documents/git/books/ -type f \
                \( -iname '*.pdf' -o -iname '*.epub' -o -iname '*.djvu' \) |
                fzf --prompt="📚 Book > ")

              if [[ -n "$file" ]]; then
                zathura "$file" >/dev/null 2>&1 &
                disown
              fi
            }

         cdb() {
             local target
             if [[ -z "$1" ]]; then
               cd ..
               return
             fi
             # Nếu là số: lùi n cấp
             if [[ "$1" =~ ^[0-9]+$ ]]; then
               local dots=""
               for i in {1..$1}; do dots="../$dots"; done
               cd "$dots"
               return
             fi
             # Nếu là chữ: tìm ngược theo tên
             target=$(echo "$PWD" | grep -oEi ".*$1[^/]*" | head -n 1)
             if [[ -n "$target" && "$target" != "$PWD" && -d "$target" ]]; then
               cd "$target"
             else
               echo "❌ Không tìm thấy cấp nào tên '$1'"
             fi
         }


         y() {
             local tmp="''$(mktemp -t "yazi-cwd.XXXXXX")" cwd
             command yazi "''$@" --cwd-file="''$tmp"
             IFS= read -r -d ''' cwd < "''$tmp"
             [ "''$cwd" != "''$PWD" ] && [ -d "''$cwd" ] && builtin cd -- "''$cwd"
             rm -f -- "''$tmp"
         }

         opgw() {
           local base="$HOME/Documents/git/edux"
           local dir
           dir=$(find "$base" -mindepth 1 -maxdepth 1 \( -type d -o -type l \) -exec test -d {} \; -print | fzf)
           if [[ -n "$dir" ]]; then
             cd "$dir"
           else
             cd "$base"
           fi
         }

         opg() {
           local base="$HOME/Documents/git"
           local dir
           dir=$(find "$base" -mindepth 1 -maxdepth 1 \( -type d -o -type l \) -exec test -d {} \; -print | fzf)
           if [[ -n "$dir" ]]; then
             cd "$dir"
           else
             cd "$base"
           fi
         }
         op() {
           local user_dir="$HOME"
           local dir
           dir=$(find "$user_dir" -mindepth 1 -maxdepth 1 -type d ! -name '.*' | fzf) && cd "$dir"
         }
         qss() {
           local nix_dir="$HOME/nix"
           local git_base="$HOME/Documents/git"

           if ! tmux has-session -t nix 2>/dev/null; then
             # Window 1: Vim
             tmux new-session -d -s nix -c "$nix_dir" "vim"

             # Window 2: bash
             tmux new-window -t nix -c "$nix_dir"
           fi

           local dir
           local base="$HOME/Documents/git"

           dir=$(find "$base" -mindepth 1 -maxdepth 1 -type d ! -name '.*' | fzf)

           local name="$(basename "$dir")"

           if ! tmux has-session -t "$name" 2>/dev/null; then
             # Window 1: Vim
             tmux new-session -d -s "$name" -c "$dir" "vim"

             # Window 2: bash
             tmux new-window -t "$name:" -c "$dir"
             tmux select-window -t "$name:1" # select vim window
           fi
            if [[ -n "$TMUX" ]]; then
             tmux switch-client -t "$name"
           else
             tmux attach-session -t "$name"
           fi       
          }
        export GOPATH="$HOME/go"
        export CARGO_HOME="${config.home.homeDirectory}/.cargo"
      '';
    };
  };
}

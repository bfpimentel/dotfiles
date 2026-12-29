{ ... }:

{
  config.bfmp.hm.sharedModules = [
    (
      {
        lib,
        pkgs,
        util,
        ...
      }:
      let
        inherit (util) mapAbsolute mapDotfiles;

        zshEnv = /* bash */ ''
          export XDG_CONFIG_HOME="$HOME/.config"
          export ZDOTDIR="$XDG_CONFIG_HOME/zsh"
        '';
      in
      {
        programs = {
          bash = {
            enable = true;
            historySize = 100000;
            historyControl = [ "ignoreboth" ];
            shellOptions = [
              "autocd"
              "histappend"
            ];

            profileExtra = ''
              export XDG_CONFIG_HOME="''${XDG_CONFIG_HOME:-$HOME/.config}"
              export TMUXDIR="$XDG_CONFIG_HOME/tmux"
              export VISUAL="nvim"
              export EDITOR="$VISUAL"
              export MANPAGER="nvim +Man!"

              export ANDROID_HOME="$HOME/.nix-profile/libexec/android-sdk"
              export ANDROID_SDK_ROOT="$ANDROID_HOME"
              export ANDROID_NDK_HOME="$ANDROID_HOME/ndk/27.1.12297006"
              export NDK_HOME="$ANDROID_NDK_HOME"

              _dotfiles_bash_path=(
                  "$ANDROID_HOME/cmdline-tools/latest/bin"
                  "$ANDROID_HOME/platform-tools"
              )

              if [[ "$OSTYPE" == darwin* ]]; then
                  export DOCKER_HOST="unix:///tmp/podman/podman-machine-default-api.sock"
                  export PI_CODING_AGENT_DIR="$XDG_CONFIG_HOME/pi/agent"
                  export CLAUDE_CONFIG_DIR="$XDG_CONFIG_HOME/claude"
                  export CHROME_EXECUTABLE="$HOME/Applications/Home Manager Apps/Helium.app/Contents/MacOS/Helium"

                  _dotfiles_bash_path+=("$HOME/.lmstudio/bin")
              fi

              _dotfiles_bash_path+=("/etc/profiles/per-user/$USER/bin" "$HOME/.local/bin" "$HOME/.nix-profile/bin")
              IFS=: read -r -a _dotfiles_bash_old_path <<< "$PATH"
              _dotfiles_bash_new_path=""
              for _dotfiles_bash_dir in "''${_dotfiles_bash_path[@]}" "''${_dotfiles_bash_old_path[@]}"; do
                  [[ -n $_dotfiles_bash_dir && :$_dotfiles_bash_new_path: != *":$_dotfiles_bash_dir:"* ]] || continue
                  _dotfiles_bash_new_path="''${_dotfiles_bash_new_path:+$_dotfiles_bash_new_path:}$_dotfiles_bash_dir"
              done
              export PATH="$_dotfiles_bash_new_path"
              unset _dotfiles_bash_path _dotfiles_bash_old_path _dotfiles_bash_new_path _dotfiles_bash_dir

              # Resolve the JDK through the active Nix profile, as its store path can change.
              if _dotfiles_bash_java=$(type -P java) && _dotfiles_bash_java=$(realpath "$_dotfiles_bash_java" 2>/dev/null); then
                  _dotfiles_bash_java=''${_dotfiles_bash_java%/*}
                  export JAVA_HOME="''${_dotfiles_bash_java%/*}"
              fi
              unset _dotfiles_bash_java
            '';

            initExtra = lib.mkAfter ''
              alias gst='lazygit'
              alias visudo='sudo -E visudo'
              alias cc='cd ~/.dotfiles'
              alias ec='cd ~/.dotfiles && nvim .'
              alias hm='nh home switch ~/.dotfiles'

              if [[ "$OSTYPE" == darwin* ]]; then
                  alias os='nh darwin switch ~/.dotfiles'
              else
                  alias os='nh os switch ~/.dotfiles'
              fi

              deploy() {
                  local repo="''${DOTFILES:-$HOME/.dotfiles}"
                  command python3 "$repo/dotfiles/zsh/conf.d/deploy.py" "$@"
              }

              if command -v direnv >/dev/null; then
                  eval "$(command direnv hook bash)"
              fi

              HISTTIMEFORMAT='%F %T  '

              _dotfiles_bash_sync_history() {
                  local status=$?
                  # Incremental reads can skip commands when two shells append to the file.
                  if [[ -n ''${HISTFILE-} ]] && builtin history -a && [[ -r $HISTFILE ]]; then
                      builtin history -c
                      builtin history -r
                  fi
                  return "$status"
              }

              # Preserve the hooks installed by the terminal, the system, and direnv.
              if (( BASH_VERSINFO[0] > 5 || (BASH_VERSINFO[0] == 5 && BASH_VERSINFO[1] >= 1) )); then
                  PROMPT_COMMAND+=(_dotfiles_bash_sync_history)
              else
                  PROMPT_COMMAND="''${PROMPT_COMMAND:+$PROMPT_COMMAND$'\n'}_dotfiles_bash_sync_history"
              fi
            '';
          };

          fzf = {
            enable = true;
            enableBashIntegration = true;
          };
        };

        home.file = {
          "Documents/Vial".source = mapAbsolute "misc/vial";
          "Documents/Wallpapers".source = mapAbsolute "misc/wallpapers";
          ".local/share/antidote".source = "${pkgs.antidote}/share/antidote";
          ".zshenv".text = zshEnv;
          ".config/ghostty".source = pkgs.linkFarm "ghostty-config" (
            {
              config = mapAbsolute "dotfiles/ghostty/config";
            }
            // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
              "font-size.conf" = pkgs.writeText "ghostty-linux-font-size.conf" "font-size = 14\n";
            }
          );
        }
        // mapDotfiles [
          "git"
          "lazygit"
          "nvim"
          "tmux"
          "zsh"
        ];
      }
    )
  ];

  config.bfmp.hm.hosts.seraphim.modules = [
    (
      { util, ... }:
      let
        inherit (util) mapDotfiles;
      in
      {
        home.file =
          { }
          // mapDotfiles [
            "aerospace"
            "borders"
            "claude"
            "halo"
            "herdr"
            "pi"
            "rex"
            "tuna"
          ];
      }
    )
  ];

  config.bfmp.hm.hosts.cherubim.modules = [
    (
      { util, pkgs, ... }:
      let
        inherit (util) mapAbsolute mapDotfiles;
      in
      {
        home.file = {
          ".local/share/applications".source = mapAbsolute "dotfiles/applications";
        }
        // mapDotfiles [
          "hypr"
          "quickshell"
          "sunshine"
        ];

        services.udiskie = {
          enable = true;
          settings = {
            program_options = {
              file_manager = "${pkgs.kdePackages.dolphin}/bin/dolphin";
            };
          };
        };
      }
    )
  ];

  config.bfmp.hm.hosts.aurora.modules = [
    (
      { util, pkgs, ... }:
      let
        inherit (util) mapDotfiles;
      in
      {
        home.file =
          { }
          // mapDotfiles [
            "herdr"
          ];

        services.udiskie = {
          enable = true;
          settings = {
            program_options = {
              file_manager = "${pkgs.kdePackages.dolphin}/bin/dolphin";
            };
          };
        };
      }
    )
  ];
}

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
            historySize = null;
            historyFileSize = null;
            shellOptions = [ ];

            profileExtra = /* bash */ ''
              if [ -n "''${BASH_VERSION-}" ] && ! shopt -oq posix && [ -r "$HOME/.config/bash/.bash_profile" ]; then
                  . "$HOME/.config/bash/.bash_profile"
              fi
            '';

            initExtra = lib.mkAfter /* bash */ ''
              if [ -r "$HOME/.config/bash/.bashrc" ]; then
                  . "$HOME/.config/bash/.bashrc"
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
          "bash"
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
        inherit (util) mapAbsolute mapDotfiles;
      in
      {
        home.file =
          {
            ".XCompose".source = mapAbsolute "dotfiles/umbriel/XCompose";
            ".config/noctalia/config.toml".source = mapAbsolute "dotfiles/noctalia/config.toml";
          }
          // mapDotfiles [
            "herdr"
            "umbriel"
          ];

        home.pointerCursor = {
          enable = true;
          package = pkgs.adwaita-icon-theme;
          name = "Adwaita";
          size = 32;
        };

        services.udiskie = {
          enable = true;
          settings = {
            program_options = {
              file_manager = "${pkgs.thunar}/bin/thunar";
            };
          };
        };
      }
    )
  ];
}

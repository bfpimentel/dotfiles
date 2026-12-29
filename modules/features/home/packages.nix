{ inputs, ... }:

{
  config.bfmp.hm.sharedModules = [
    (
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          antidote

          curl
          git
          lazygit
          wget

          uv
          bun
          nodejs_22

          fastfetch
          gnupg
          libpcap
          ripgrep

          lua
        ];
      }
    )
  ];

  config.bfmp.hm.hosts.seraphim.modules = [
    inputs.halo.homeManagerModules.default
    (
      { pkgs, ... }:
      let
        androidComposition = pkgs.androidenv.composeAndroidPackages {
          platformVersions = [
            "latest"
            "36"
            "35"
          ];
          buildToolsVersions = [
            "latest"
            "36.0.0"
            "35.0.0"
          ];
          includeEmulator = false;
          includeSystemImages = false;
          includeCmake = true;
          cmakeVersions = [ "3.22.1" ];
          includeNDK = true;
          ndkVersions = [ "27.1.12297006" ];
        };
        androidSdk = androidComposition.androidsdk;

        casks = with pkgs.brewCasks; [
          bettercapture
          betterdisplay
          bruno
          ghostty
          helium-browser
          motrix
          notproton
          openusage
          shottr
          the-unarchiver
          vial
          xcodes-app

          (aerospace.overrideAttrs (oldAttrs: {
            # brew-nix uses the cask artifact path as the destination, which
            # leaves the app nested under AeroSpace-vX.Y.Z. Install the bundle
            # directly under Applications instead, while retaining the CLI.
            installPhase = ''
              runHook preInstall

              mkdir -p $out/Applications/AeroSpace.app $out/bin
              cp -R . $out/Applications/AeroSpace.app/
              install -m755 ../bin/aerospace $out/bin/aerospace

              runHook postInstall
            '';

            meta = oldAttrs.meta // {
              mainProgram = "aerospace";
            };
          }))

          (claude.overrideAttrs {
            # brew-nix adds a bin/claude wrapper that launches the desktop app,
            # which shadows Claude Code from llm-agents. Keep only the bundle.
            postFixup = ''
              rm -rf $out/bin
            '';
          })

          (docker-desktop.overrideAttrs {
            # brew-nix ignores the cask's binary stanzas and only wraps the
            # backend. Expose the bundled CLI tools instead.
            postFixup = ''
              rm -rf $out/bin
              mkdir -p $out/bin
              ln -s $out/Applications/Docker.app/Contents/Resources/bin/* $out/bin/
            '';
          })
        ];
      in
      {
        services.halo.enable = true;

        home = {
          packages =
            with pkgs;
            [
              inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.herdr
              inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex

              nh

              mole-cleaner

              tmux
              rsync
              direnv
              pnpm
              (python3.withPackages (pythonPackages: [
                pythonPackages.pexpect
              ]))

              androidSdk
              cocoapods
              esbuild
              jdk

              nerd-fonts.symbols-only
              nerd-fonts.iosevka
            ]
            ++ casks;

        };
      }
    )
  ];

  config.bfmp.hm.hosts.aurora.modules = [
    (
      { pkgs, ... }:
      let
        heliumPackage = inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default;
        helium = pkgs.symlinkJoin {
          name = "helium-${heliumPackage.version}";
          paths = [ heliumPackage ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          inherit (heliumPackage) meta;
          postBuild = ''
            # This Helium build reads user dead-key rules through GTK on X11.
            unlink "$out/bin/helium"
            makeWrapper ${pkgs.lib.getExe heliumPackage} "$out/bin/helium" \
              --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath [ pkgs.gtk3 ]} \
              --set GTK_IM_MODULE simple \
              --add-flags '--ozone-platform=x11 --gtk-version=3'
          '';
        };

        ghostty = pkgs.symlinkJoin {
          name = "ghostty-${pkgs.ghostty.version}";
          paths = [ pkgs.ghostty ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          inherit (pkgs.ghostty) meta;
          postBuild = ''
            # Use GTK's built-in compose handler for dead keys on Wayland.
            unlink "$out/bin/ghostty"
            makeWrapper ${pkgs.ghostty}/bin/ghostty "$out/bin/ghostty" \
              --set GTK_IM_MODULE simple

            # KDE can launch Ghostty through D-Bus or its systemd user service.
            sed -i "s|${pkgs.ghostty}/bin/ghostty|$out/bin/ghostty|g" \
              "$out/share/dbus-1/services/com.mitchellh.ghostty.service" \
              "$out/share/systemd/user/app-com.mitchellh.ghostty.service"
          '';
        };
      in
      {
        home.packages = with pkgs; [
          inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.herdr
          inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex

          ghostty
          helium
          thunar
          zsh
          nerd-fonts.iosevka
        ];
      }
    )
  ];

  config.bfmp.hm.hosts.cherubim.modules = [
    (
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          zsh

          bitwarden-cli
          mcporter

          hypridle
          hyprland
          hyprlock
          hyprpaper
          hyprpwcenter

          cliphist
          grim
          libnotify
          playerctl
          quickshell
          satty
          slurp
          wl-clipboard

          xdg-desktop-portal
          xdg-desktop-portal-gtk
          xdg-desktop-portal-hyprland

          peazip
          ungoogled-chromium
          vial

          kdePackages.dolphin

          qt6.qtbase
          qt6.qtdeclarative
          qt6.qttools

          hanken-grotesk
          nerd-fonts.symbols-only
          nerd-fonts.victor-mono
          nerd-fonts.iosevka
        ];
      }
    )
  ];

  config.bfmp.hm.hosts.powers.modules = [
    (
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          zsh

          ncdu
        ];
      }
    )
  ];

  config.bfmp.hm.hosts.thronos.modules = [
    (
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          zsh
        ];
      }
    )
  ];
}

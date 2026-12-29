{ config, inputs, ... }:

{
  config.bfmp.darwin.sharedModules = [
    inputs.determinate.darwinModules.default
    (
      { ... }:
      {
        determinateNix = {
          enable = true;
          customSettings.extra-trusted-users = [ "bruno" ];
        };
        system.stateVersion = 6;
      }
    )
  ];

  config.bfmp.darwin.hosts.seraphim.modules =
    config.bfmp.hm.systemModules.seraphim
    ++ config.bfmp.darwin.sharedModules
    ++ [
      (
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          options.bfmp.kanata.enable = lib.mkEnableOption "Kanata and the installed Karabiner DriverKit daemon";

          config = {
            # Requires /nix on a case-sensitive APFS volume.
            determinateNix.customSettings.use-case-hack = false;
            networking.hostName = "seraphim";
            nixpkgs.hostPlatform = "aarch64-darwin";
            system.primaryUser = "bruno";
            users.users.bruno.home = "/Users/bruno";

            launchd.daemons = lib.mkIf config.bfmp.kanata.enable {
              # Kanata requires root to access the keyboard and DriverKit socket.
              kanata.serviceConfig = {
                ProgramArguments = [
                  (lib.getExe pkgs.kanata)
                  "--no-wait"
                  "--cfg"
                  (toString config.home-manager.users.bruno.xdg.configFile."kanata/kanata.kbd".source)
                ];
                RunAtLoad = true;
                KeepAlive.SuccessfulExit = false;
                ThrottleInterval = 10;
              };

              # The standalone driver installer does not register its daemon.
              kanata-virtual-hid.serviceConfig = {
                ProgramArguments = [
                  "/Library/Application Support/org.pqrs/Karabiner-DriverKit-VirtualHIDDevice/Applications/Karabiner-VirtualHIDDevice-Daemon.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Daemon"
                ];
                KeepAlive = true;
                ThrottleInterval = 10;
              };
            };
          };
        }
      )
    ];
}

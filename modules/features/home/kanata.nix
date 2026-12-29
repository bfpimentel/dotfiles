{ ... }:

let
  kanataConfig = platform: { lib, pkgs, ... }: {
    home.packages = [ pkgs.kanata ];
    xdg.configFile."kanata/kanata.kbd".source = pkgs.writeTextFile {
      name = "kanata-${platform}.kbd";
      text =
        builtins.readFile (../../../dotfiles/kanata + "/${platform}.kbd")
        + "\n"
        + builtins.readFile ../../../dotfiles/kanata/home-row.kbd;
      checkPhase = ''
        ${lib.getExe pkgs.kanata} --check --cfg "$target"
      '';
    };
  };
in
{
  config.bfmp.hm.hosts.aurora.modules = [
    (kanataConfig "linux")
    (
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        systemd.user.services.kanata = {
          Unit.Description = "Kanata laptop keyboard remapper";
          Service = {
            ExecStart = "${lib.getExe pkgs.kanata} --no-wait --cfg ${
              config.xdg.configFile."kanata/kanata.kbd".source
            }";
            Restart = "on-failure";
            RestartSec = 5;
          };
          Install.WantedBy = [ "default.target" ];
        };
      }
    )
  ];

  config.bfmp.hm.hosts.seraphim.modules = [ (kanataConfig "macos") ];
}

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
        { ... }:
        {
          # Requires /nix on a case-sensitive APFS volume.
          determinateNix.customSettings.use-case-hack = false;
          networking.hostName = "seraphim";
          nixpkgs.hostPlatform = "aarch64-darwin";
          system.primaryUser = "bruno";
          users.users.bruno.home = "/Users/bruno";
        }
      )
    ];
}

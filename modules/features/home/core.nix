{
  config,
  inputs,
  lib,
  ...
}:

let
  cfg = config.bfmp.hm;

  nixpkgsModule.nixpkgs = {
    overlays = cfg.overlays;
    config = {
      allowUnfree = true;
      android_sdk.accept_license = true;
    };
  };
in
{
  config.flake.homeConfigurations = lib.mapAttrs' (
    hostname: profile:
    lib.nameValuePair "bruno@${hostname}" (
      profile.homeManager.lib.homeManagerConfiguration {
        pkgs = profile.homeManager.inputs.nixpkgs.legacyPackages.${profile.arch};
        modules = [ nixpkgsModule ] ++ cfg.sharedModules ++ profile.modules;
      }
    )
  ) cfg.hosts;

  config.bfmp.hm = {
    systemModules = lib.mapAttrs (_: profile: [
      nixpkgsModule
      (
        if lib.hasSuffix "-darwin" profile.arch then
          profile.homeManager.darwinModules.home-manager
        else
          profile.homeManager.nixosModules.home-manager
      )
      {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          users.bruno.imports = cfg.sharedModules ++ profile.modules;
        };
      }
    ]) cfg.hosts;

    hosts = {
      seraphim.arch = "aarch64-darwin";
      cherubim.arch = "x86_64-linux";
      powers.arch = "x86_64-linux";
      thronos.arch = "aarch64-linux";
      aurora = {
        arch = "aarch64-linux";
        homeManager = inputs.aurora-home-manager;
      };
    };

    overlays = [
      inputs.brew-nix.overlays.default
    ];
  };

  config.bfmp.hm.sharedModules = [
    (
      { ... }:
      {
        home = {
          username = "bruno";
          stateVersion = "25.11";
        };

        programs.home-manager.enable = true;
      }
    )
  ];

  config.bfmp.hm.hosts.seraphim.modules = [
    (
      { ... }:
      {
        home.homeDirectory = "/Users/bruno";
      }
    )
  ];

  config.bfmp.hm.hosts.aurora.modules = [
    (
      { ... }:
      {
        home.homeDirectory = "/home/bruno";
      }
    )
  ];

  config.bfmp.hm.hosts.cherubim.modules = [
    (
      { ... }:
      {
        home.homeDirectory = "/home/bruno";
      }
    )
  ];

  config.bfmp.hm.hosts.powers.modules = [
    (
      { ... }:
      {
        home.homeDirectory = "/home/bruno";
      }
    )
  ];

  config.bfmp.hm.hosts.thronos.modules = [
    (
      { ... }:
      {
        home.homeDirectory = "/home/bruno";
      }
    )
  ];
}

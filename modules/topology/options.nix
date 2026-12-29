{ inputs, lib, ... }:

let
  inherit (lib) mkOption;
  types = lib.types;
in
{
  options.bfmp = {
    hm = {
      systemModules = mkOption {
        type = types.attrsOf (types.listOf types.deferredModule);
        description = "Home Manager integration modules that system hosts can import by profile name.";
      };

      overlays = mkOption {
        type = types.listOf types.raw;
        default = [ ];
      };

      sharedModules = mkOption {
        type = types.listOf types.deferredModule;
        default = [ ];
      };

      hosts = mkOption {
        type = types.attrsOf (
          types.submodule {
            options = {
              arch = mkOption {
                type = types.str;
              };

              homeManager = mkOption {
                type = types.raw;
                default = inputs.home-manager;
                description = "The Home Manager flake used by this host.";
              };

              modules = mkOption {
                type = types.listOf types.deferredModule;
                default = [ ];
              };
            };
          }
        );
        default = { };
      };
    };

    darwin = {
      sharedModules = mkOption {
        type = types.listOf types.deferredModule;
        default = [ ];
      };

      hosts = mkOption {
        type = types.attrsOf (
          types.submodule {
            options.modules = mkOption {
              type = types.listOf types.deferredModule;
              default = [ ];
            };
          }
        );
        default = { };
      };
    };

    nixos = {
      sharedModules = mkOption {
        type = types.listOf types.deferredModule;
        default = [ ];
      };

      hosts = mkOption {
        type = types.attrsOf (
          types.submodule {
            options = {
              nixpkgs = mkOption {
                type = types.raw;
                default = inputs.nixpkgs;
                description = "The nixpkgs flake used to evaluate this host.";
              };

              modules = mkOption {
                type = types.listOf types.deferredModule;
                default = [ ];
              };
            };
          }
        );
        default = { };
      };
    };
  };
}

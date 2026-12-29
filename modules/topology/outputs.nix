{
  config,
  inputs,
  ...
}:

let
  cfg = config.bfmp;
in
{
  flake = {
    darwinConfigurations = builtins.mapAttrs (
      _: hostConfig: inputs.nix-darwin.lib.darwinSystem { inherit (hostConfig) modules; }
    ) cfg.darwin.hosts;

    nixosConfigurations = builtins.mapAttrs (
      _: hostConfig: hostConfig.nixpkgs.lib.nixosSystem { inherit (hostConfig) modules; }
    ) cfg.nixos.hosts;
  };
}

{ config, inputs, ... }:

let
  inherit (inputs) aurora;
  inherit (aurora.inputs) apple-silicon nixpkgs;
in
{
  config.bfmp.nixos.hosts.aurora = {
    inherit nixpkgs;
    modules = config.bfmp.hm.systemModules.aurora ++ [
      apple-silicon.nixosModules.default
      aurora.nixosModules.default
      aurora.nixosModules.image
      aurora.nixosModules.installed
      (
        { lib, ... }:
        {
          nixpkgs.hostPlatform = "aarch64-linux";
          nixpkgs.overlays = [
            apple-silicon.overlays.default
            aurora.overlays.default
          ];
          nix.registry.nixpkgs.flake = lib.mkDefault nixpkgs;

          networking.hostName = "aurora";
          aurora.desktop = "minimal";
          aurora.update.flake = "/home/bruno/.dotfiles#aurora";
          system.stateVersion = "26.05";

          programs.umbriel.enable = true;
          programs.noctalia.enable = true;
          programs.nh.enable = true;
          services.udisks2.enable = true;

          services.displayManager.noctalia-greeter = {
            enable = true;
            settings.session.default = "umbriel";
          };
          environment.pathsToLink = [ "/share/wayland-sessions" ];

          # Home Manager installs into the account created by Aurora's setup.
          users.groups.bruno.gid = 1000;
          users.users.bruno = {
            isNormalUser = true;
            description = "Bruno Pimentel";
            uid = 1000;
            group = "bruno";
            extraGroups = [
              "wheel"
              "kanata"
              "uinput"
            ];
          };
          home-manager.backupFileExtension = "hm-backup";

          hardware.uinput.enable = true;
          users.groups.kanata = { };
          services.udev.extraRules = ''
            SUBSYSTEM=="input", KERNEL=="event*", ATTRS{name}=="Apple MTP keyboard", ATTRS{id/bustype}=="0019", GROUP="kanata", MODE="0660"
          '';

          # The installer records these filesystem identities in machine.nix.
          aurora.imageLayout = lib.mkForce {
            rootUUID = "8f508332-e6fc-42fd-84fe-bb12049c5fee";
            bootUUID = "fa33f9e2-8669-4bfe-a2f7-c5a2dd799a6c";
            efiUUID = "7269-0EA0";
            perInstallDevices = true;
          };
        }
      )
    ];
  };
}

{ config, lib, ... }:

let
  hardwareModules = [
    (
      # Generated configuration. Override through other modules.
      {
        lib,
        modulesPath,
        ...
      }:

      {
        imports = [
          (modulesPath + "/profiles/qemu-guest.nix")
        ];

        boot.initrd.availableKernelModules = [
          "xhci_pci"
          "virtio_scsi"
        ];
        boot.initrd.kernelModules = [ ];
        boot.kernelModules = [ ];
        boot.extraModulePackages = [ ];

        fileSystems."/" = {
          device = "/dev/disk/by-uuid/79980077-a367-4073-b32c-16a880d37e44";
          fsType = "ext4";
        };

        fileSystems."/boot" = {
          device = "/dev/disk/by-uuid/2B60-4F15";
          fsType = "vfat";
          options = [
            "fmask=0022"
            "dmask=0022"
          ];
        };

        swapDevices = [ ];

        # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
        # (the default) this is the recommended approach. When using systemd-networkd it's
        # still possible to use this option, but it's recommended to use it in conjunction
        # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
        networking.useDHCP = lib.mkDefault true;
        # networking.interfaces.eth0.useDHCP = lib.mkDefault true;

        nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";
      }
    )
  ];
in
{
  config.bfmp.nixos.hosts.thronos.modules = lib.mkMerge [
    (lib.mkBefore (config.bfmp.hm.systemModules.thronos ++ config.bfmp.nixos.sharedModules))
    hardwareModules
  ];
}

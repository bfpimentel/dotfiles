# bfpimentel's dotfiles

## Introduction

This is a heavily opinionated and personal dotfiles repository using Nix with the Dendritic pattern.

It's intended to be fully reproducible, although I'm not ensuring anything.

Most app configuration lives in `dotfiles/` and is linked with Home Manager helpers from `modules/features/home/util.nix`.

On each host that runs herdr, register the bundled navigation plugin after Home Manager links the config:

```sh
herdr plugin link "$HOME/.config/herdr/plugins/vim-herdr-navigation"
```

Herdr stores the registration in `dotfiles/herdr/plugins.local.json` because it contains absolute paths for the current host.

## Hosts

- `seraphim`: Nix Darwin Host (`aarch64-darwin`), Home Manager, Homebrew Casks.
- `cherubim`: NixOS Host (`x86_64-linux`), Hyprland, Game streaming setup (out of service)
- `powers`: NixOS Host (`x86_64-linux`), Wireguard client, Docker containers.
- `thronos`: NixOS Host (`aarch64-linux`), Wireguard server for tunneling local network.
- `aurora`: Apple Silicon NixOS host (`aarch64-linux`) with Aurora's minimal profile, Umbriel, and Noctalia.

Aurora uses its installer modules for boot and networking, and Home Manager
applies the shared home configuration to the local owner account.
Its host-specific configuration is in `modules/features/nixos/hardware/aurora.nix`.

Noctalia Greeter signs you into Umbriel on Aurora. If the greeter fails, press `Ctrl+Alt+F3`, sign in at the text console, and run `start-umbriel`. Umbriel starts the Noctalia shell automatically. The tracked Noctalia defaults live in `dotfiles/noctalia/config.toml`. Noctalia saves GUI changes locally in `~/.local/state/noctalia/settings.toml`, which takes precedence over the defaults.

On Seraphim, install and activate the standalone Karabiner DriverKit VirtualHIDDevice extension before setting `bfmp.kanata.enable = true;` in the Seraphim configuration in `modules/features/darwin/core.nix`. Rebuild the Darwin configuration to start both daemons, and grant Input Monitoring to Kanata if macOS prompts for it. [Kanata macOS setup](https://github.com/jtroo/kanata/blob/main/docs/setup-macos.md)

## Structure

```text
.
├── flake.nix                  # Flake entry point; imports ./modules through flake-parts
├── dotfiles                   # App config sources linked into $HOME
├── secrets                    # agenix definitions and encrypted secrets
├── misc                       # Extra managed files, such as Vial layouts and wallpapers
└── modules
    ├── default.nix            # Auto-imports all Nix modules under the 'modules' folder
    ├── topology               # bfmp options and generated flake outputs
    └── features
        ├── home               # Home Manager users, packages, files, SSH, Neovim, Homebrew
        ├── darwin             # Darwin system config
        └── nixos              # NixOS boot, users, networking, display, secrets, services
            ├── hardware       # Host hardware definitions
            └── containers     # OCI declarative containers (docker)
```

Feature modules can also be moved into `archive` folders and they will not be resolved by the flake.

## Design

The repository is organized around the `bfmp` topology:

```nix
bfmp = {
    nixos = {
        sharedModules = [];    # module bundle selected by NixOS hosts.
        hosts = {
            <host> = {
                modules = [];  # adds host-specific nixos modules.
            }
        };
    };
    darwin = {
        sharedModules = [];    # module bundle selected by Darwin hosts.
        hosts = {
            <host> = {
                modules = [];  # adds host-specific nix-darwin modules.
            }
        };
    };
    hm = {
        sharedModules = [];    # applies Home Manager modules to every home profile.
        hosts = {
            <host> = {
                modules = [];  # adds host-specific Home Manager modules.
            }
        };
    };
};
```

System hosts compose their module lists explicitly. They can include
`bfmp.hm.systemModules.<profile>` to integrate a Home Manager profile.
The same profile remains available as a standalone Home Manager output.

## Backlog

- Make the shared Bash `deploy` function available only with its Python dependencies, including `pexpect`.

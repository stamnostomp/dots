{
  description = "NixOS configuration for stamno";

  nixConfig = {
    extra-substituters = [ "https://deadlock-mod-manager.cachix.org" ];
    extra-trusted-public-keys = [
      "deadlock-mod-manager.cachix.org-1:wUjtzL6yN2i9zTq1YrXHBr0mx3LP7tBGsosk3N+/A/M="
    ];
  };

  inputs = {
    # Core dependencies
    # NOTE: nixos-unstable-small has almost no binary cache lag coverage.
    # Fresh revs (e.g. 7a1ebac from today) force multi-hour source builds of
    # freecad/ifcopenshell. Use full nixos-unstable for cache hits.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Home manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Hardware support
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Add NUR (Nix User Repository)
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Pulsar gaming mouse configuration tool (GUI + CLI)
    pulsar-mouse-linux = {
      url = "github:packerlschupfer/pulsar-mouse-linux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Zen Browser (Firefox-based)
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # Deadlock Mod Manager pinned to the latest upstream release tag.
    # Do NOT follow `main` here: the hash-bot commits to main several times a
    # day and those HEADs are usually NOT on their Cachix cache, which forces
    # multi-hour local rebuilds. Pin the release tag instead and bump it with
    # the `update-dmm` alias in the dev shell when a new release comes out.
    deadlock-mod-manager = {
      url = "github:deadlock-mod-manager/deadlock-mod-manager/v2.3.0";
    };

    # Minimal RemoteDesktop portal for Hyprland. xdg-desktop-portal-hyprland
    # does not implement org.freedesktop.portal.RemoteDesktop, so KDE Connect
    # remote input fails with "RemoteDesktop portal not authenticated".
    hyprland-remote-portal = {
      url = "github:TheWolfStreet/hyprland-remote-portal";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NOTE (2026-12-12): Hermes Agent temporarily NOT installed in any
    # config - its hermes-webapp Vite build OOM-kills (exit 137) even on
    # the 192.168.1.200 remote builder, failing every config build.
    # Input kept (unused) for easy re-add: restore the home.packages
    # entry in home/stamno/programs.nix once the builder memory issue
    # is fixed. See git history for the removed lines.
    # Hermes Agent (NousResearch). Packaged upstream with uv2nix; like
    # mistral-vibe we do NOT make its nixpkgs follow ours, so it builds
    # against the nixpkgs rev its own flake.lock was tested with.
    hermes-agent.url = "github:NousResearch/hermes-agent";

  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nixos-hardware,
      nur,
      pulsar-mouse-linux,
      zen-browser,
      deadlock-mod-manager,
      hyprland-remote-portal,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      overlays = [
        # Use the new NUR overlay syntax
        nur.overlays.default

        # Pulsar mouse tool (provides pkgs.pulsar-mouse-linux)
        pulsar-mouse-linux.overlays.default

        # Add our custom packages overlay
        (final: prev: {
          # NOTE: the vendored ./pkgs/opencode/package.nix override that used to
          # live here is gone: it pinned opencode 2.2.5 with a hand-patched
          # node_modules hash from nixpkgs master commit c399e1b. Upstream
          # nixpkgs is now well past that commit and ships a newer opencode
          # (2.4.1), so we use the upstream package again. The vendored
          # pkgs/opencode/package.nix was removed as dead code.
        })
      ];
      pkgs = import nixpkgs {
        inherit system overlays;
        config.allowUnfree = true;
      };

      # Shared host configuration with an explicitly selected desktop session.
      mkSystem =
        hostname: desktopEnvironment:
        let
          hostModules =
            (if hostname == "laptop" then [ nixos-hardware.nixosModules.lenovo-thinkpad-t480 ] else [ ])
            ++ [
              ./hosts/${hostname}/hardware.nix
              ./hosts/${hostname}
            ];
          desktopModule = ./modules/system/desktops/${desktopEnvironment}.nix;
        in
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs hostname desktopEnvironment; };
          modules = hostModules ++ [
            desktopModule
            {
              nixpkgs.hostPlatform = system;
              networking.hostName = hostname;
              _module.args.inputs = inputs;
              _module.args.self = self;
              nixpkgs.overlays = overlays;
              nix.settings = {
                extra-substituters = [ "https://deadlock-mod-manager.cachix.org" ];
                extra-trusted-public-keys = [
                  "deadlock-mod-manager.cachix.org-1:wUjtzL6yN2i9zTq1YrXHBr0mx3LP7tBGsosk3N+/A/M="
                ];
              };
              environment.systemPackages = [ inputs.zen-browser.packages."${system}".default ];
              home-manager = {
                useGlobalPkgs = true;
                backupFileExtension = "backup";
                useUserPackages = true;
                extraSpecialArgs = { inherit inputs hostname desktopEnvironment; };
                users.stamno = import ./home/stamno;
              };
            }
            home-manager.nixosModules.home-manager
          ];
        };
    in
    {
      formatter.${system} = pkgs.nixfmt;

      checks.${system} =
        let
          evalCheck = name: cfg:
            pkgs.runCommand "${name}-eval-check" { } ''
              echo "${name}: checking evaluation..."
              test -n "${cfg.config.system.build.toplevel.drvPath}"
              touch $out
            '';
          activationCheck = name: drvPath:
            pkgs.runCommand "${name}-activation-check" { } ''
              echo "${name}: checking activation package evaluation..."
              test -n "${drvPath}"
              touch $out
            '';
        in
        {
          eval-desktop-hyprland = evalCheck "desktop-hyprland" self.nixosConfigurations.desktop-hyprland;
          eval-desktop-plasma = evalCheck "desktop-plasma" self.nixosConfigurations.desktop-plasma;
          eval-desktop-openbox = evalCheck "desktop-openbox" self.nixosConfigurations.desktop-openbox;
          eval-desktop-dwm = evalCheck "desktop-dwm" self.nixosConfigurations.desktop-dwm;
          eval-laptop = evalCheck "laptop" self.nixosConfigurations.laptop;
          eval-home-desktop = activationCheck "home-desktop" self.homeConfigurations."stamno@desktop".activationPackage.drvPath;
          eval-home-laptop = activationCheck "home-laptop" self.homeConfigurations."stamno@laptop".activationPackage.drvPath;
        };

      nixosConfigurations = {
        desktop-hyprland = mkSystem "desktop" "hyprland";
        desktop-plasma = mkSystem "desktop" "plasma";
        desktop-openbox = mkSystem "desktop" "openbox";
        desktop-dwm = mkSystem "desktop" "dwm";
        laptop = mkSystem "laptop" "hyprland";
      };

      # Standalone home-manager configuration for non-NixOS systems
      homeConfigurations = {
        "stamno@desktop" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit inputs;
            hostname = "desktop";
            desktopEnvironment = "hyprland";
          };
          modules = [
            ./home/stamno
          ];
        };

        "stamno@laptop" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit inputs;
            hostname = "laptop";
            desktopEnvironment = "hyprland";
          };
          modules = [
            ./home/stamno
          ];
        };
      };

      packages.${system} = {
        # Direct handle on the upstream flake package (see update-dmm alias)
        deadlock-mod-manager = deadlock-mod-manager.packages.${system}.default;
      };

      # Add specific shells for each target
      devShells.${system} = {
        default = pkgs.mkShell {
          buildInputs = with pkgs; [
            git
            nixfmt
            ripgrep
            fd
            jq
            gh
          ];

          shellHook = ''
            # Export NIX_SHELL to ensure Fish and Tide detect we're in a Nix shell
            export IN_NIX_SHELL=1
            export NIX_SHELL_NAME="nixos-config"

            # Create helpful aliases that explicitly specify the hostname
            alias ll="ls -la"
            alias rebuild-desktop="nixos-rebuild switch --flake .#desktop-hyprland"
            alias rebuild-laptop="nixos-rebuild switch --flake .#laptop"
            alias check="nix flake check"
            # Bump the deadlock-mod-manager input to the newest upstream release
            alias update-dmm='tag=$(gh release list -R deadlock-mod-manager/deadlock-mod-manager --limit 1 --json tagName --jq ".[0].tagName"); sed -i "s|deadlock-mod-manager/v[0-9.]*\"|deadlock-mod-manager/$tag\"|" flake.nix && nix flake lock --update deadlock-mod-manager && echo "deadlock-mod-manager bumped to $tag"'

            # Show which configuration we're working with
            echo "NixOS Configuration Development Shell"
            echo "Available commands:"
            echo "  rebuild-desktop   - Rebuild the desktop configuration"
            echo "  rebuild-laptop    - Rebuild the laptop configuration"
            echo "  check             - Check the flake"
            echo "  update-dmm        - Bump deadlock-mod-manager to latest release"

            # Execute fish with proper environment
            exec ${pkgs.fish}/bin/fish
          '';
        };

        # Add specific shells for each target
        desktop = pkgs.mkShell {
          buildInputs = with pkgs; [
            git
            nixfmt
            ripgrep
            fd
            jq
          ];
          shellHook = ''
            export IN_NIX_SHELL=1
            export NIX_SHELL_NAME="nixos-desktop"
            echo "Building for: desktop"

            # Create helpful aliases
            alias ll="ls -la"
            alias rebuild="nixos-rebuild switch --flake .#desktop-hyprland"
            alias check="nix flake check"

            exec ${pkgs.fish}/bin/fish
          '';
        };

        laptop = pkgs.mkShell {
          buildInputs = with pkgs; [
            git
            nixfmt
            ripgrep
            fd
            jq
          ];
          shellHook = ''
            export IN_NIX_SHELL=1
            export NIX_SHELL_NAME="nixos-laptop"
            echo "Building for: laptop"

            # Create helpful aliases
            alias ll="ls -la"
            alias rebuild="nixos-rebuild switch --flake .#laptop"
            alias check="nix flake check"

            exec ${pkgs.fish}/bin/fish
          '';
        };
      };
    };
}

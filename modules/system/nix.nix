{inputs, ...}: {
  flake.modules.nixos.nix = {pkgs, ...}: {
    imports = [inputs.determinate.nixosModules.default];

    environment.systemPackages = [
      inputs.determinate.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    nix = {
      gc.automatic = false;

      settings = {
        flake-registry = "/etc/nix/registry.json";
        auto-optimise-store = true;
        builders-use-substitutes = true;
        allowed-users = ["@wheel"];
        trusted-users = ["@wheel"];
        commit-lockfile-summary = "chore: Update flake.lock";
        accept-flake-config = true;
        keep-derivations = true;
        keep-outputs = true;
        warn-dirty = false;
        sandbox = true;
        cores = 2;
        max-jobs = 2;
        keep-going = true;
        log-lines = 20;
        extra-experimental-features = [
          "flakes"
          "nix-command"
          "pipe-operators"
        ];
        substituters = ["https://cache.nixos.org" "https://nix-community.cachix.org" "https://noctalia.cachix.org"];
        trusted-public-keys = ["nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=" "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="];
      };

      # extraOptions = ''
      #   !include ${config.age.secrets.github-token.path}
      # '';
    };

    systemd.services.nix-daemon = {
      enable = true;
      environment.TMPDIR = "/var/tmp";
    };

    nixpkgs = {
      config = {
        allowUnfree = true;
        allowBroken = true;
      };
    };
  };
}

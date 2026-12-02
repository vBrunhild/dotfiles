{
  config,
  inputs,
  ...
}: let
  inherit (config.flake) wrappers;

  packages = pkgs: rec {
    path-server = pkgs.callPackage ./_path-server.nix {
      inherit inputs;
      craneLib = inputs.crane.mkLib pkgs;
    };

    neovim = pkgs.callPackage ./_neovim.nix {
      inherit inputs path-server;
      ripgrep = wrappers.ripgrep.wrap {inherit pkgs;};
    };
  };
in {
  perSystem = {pkgs, ...}: {
    packages = packages pkgs;
  };

  flake.modules.nixos.neovim = {pkgs, ...}: {
    environment.systemPackages = [(packages pkgs).neovim];

    environment.variables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };
}

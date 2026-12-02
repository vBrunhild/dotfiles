{
  perSystem = {pkgs, ...}: {
    packages.playwright-cli = pkgs.callPackage ./_package.nix {};
  };

  flake.modules.nixos.playwright-cli = {pkgs, ...}: {
    nixpkgs.overlays = [
      (final: _: {playwright-cli = final.callPackage ./_package.nix {};})
    ];

    environment.systemPackages = [pkgs.playwright-cli];
  };
}

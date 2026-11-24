{inputs, ...}: let
  bitbucket-cli = pkgs:
    pkgs.buildGoModule {
      pname = "bitbucket-cli";
      inherit (inputs._meta.bitbucket-cli) version;
      src = inputs.bitbucket-cli;
      vendorHash = "sha256-lkcck6ZdcBrCKRWATdbuhlOI8elfQh8yg1i4ePEzBaA=";

      ldflags = [
        "-s"
        "-w"
      ];

      doCheck = false;
    };
in {
  perSystem = {pkgs, ...}: {
    packages.bitbucket-cli = bitbucket-cli pkgs;
  };

  flake.modules.nixos.bitbucket-cli = {pkgs, ...}: {
    environment.systemPackages = [(bitbucket-cli pkgs)];
  };
}

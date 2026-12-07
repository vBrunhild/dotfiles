{inputs, ...}: let
  open-code-review = pkgs:
    pkgs.buildGoModule {
      pname = "open-code-review";
      inherit (inputs._meta.open-code-review) version;
      src = inputs.open-code-review;
      vendorHash = "sha256-60Z3sPZEW4ELAS5KjtJZ9QaR5oekmnqe1PSLz7hOwkY=";

      subPackages = ["cmd/opencodereview"];
      ldflags = [
        "-s"
        "-w"
        "-X main.Version=v${inputs._meta.open-code-review.version}"
      ];

      postInstall = ''
        mv $out/bin/opencodereview $out/bin/ocr
      '';

      doCheck = false;

      meta.mainProgram = "ocr";
    };
in {
  perSystem = {pkgs, ...}: {
    packages.open-code-review = open-code-review pkgs;
  };

  flake.modules.nixos.open-code-review = {pkgs, ...}: {
    nixpkgs.overlays = [
      (final: _: {open-code-review = open-code-review final;})
    ];

    environment.systemPackages = [pkgs.open-code-review];
  };
}

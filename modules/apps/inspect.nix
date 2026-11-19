{inputs, ...}: {
  flake.modules.nixos.inspect = {pkgs, ...}: let
    inspect = inputs.inspect.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in {
    environment.systemPackages = [
      (inspect.overrideAttrs {dontCargoUseSystemLibs = true;})
    ];
  };
}

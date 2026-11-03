{inputs, ...}: {
  flake.modules.nixos.inspect = {pkgs, ...}: {
    environment.systemPackages = [
      inputs.inspect.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}

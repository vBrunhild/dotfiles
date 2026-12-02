{
  flake.modules.nixos.podman = {
    pkgs,
    lib,
    ...
  }: {
    # TEMP: remove once nixpkgs ships a podman release containing
    # podman-container-tools/podman#30243 (fixes rootless exec under
    # crun >= 1.31, see containers/crun#2466).
    nixpkgs.overlays = [
      (final: prev: {
        podman = prev.podman.overrideAttrs (old: {
          patches =
            (old.patches or [])
            ++ [
              (final.fetchpatch {
                name = "podman-clamp-exec-oom-score-adj.patch";
                url = "https://github.com/podman-container-tools/podman/commit/5a5bcb889301093070e8067f54189d8a0b053f89.patch";
                includes = ["libpod/oci_conmon_exec_common.go"];
                hash = "sha256-HftrqQrEmX70vmS8HAugeltPSETTzjHjZGPyNq/ygQY=";
              })
            ];
        });
      })
    ];

    environment.systemPackages = [pkgs.docker-compose];

    virtualisation = {
      containers.enable = true;
      podman = {
        enable = true;
        dockerCompat = true;
        dockerSocket.enable = true;
        defaultNetwork.settings.dns_enabled = true;
      };
    };
  };
}

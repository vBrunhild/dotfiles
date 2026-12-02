{
  config,
  inputs,
  ...
}: let
  inherit (config.flake) wrappers;
  inherit (config.meta) username;
in {
  flake.wrappers.nushell = {
    config,
    lib,
    pkgs,
    wlib,
    ...
  }: let
    zoxide-init =
      pkgs.runCommand
      "zoxide-init.nu"
      {nativeBuildInputs = [pkgs.zoxide];}
      ''
        zoxide init nushell > $out
      '';

    vendored = drv:
      drv.overrideAttrs {dontCargoUseSystemLibs = true;};

    inherit (pkgs.stdenv.hostPlatform) system;

    nushell = (vendored inputs.nushell.packages.${system}.nushell)
        .overrideAttrs {doCheck = false;};

    nushellPlugins = inputs.nushell.legacyPackages.${system}.nushellPlugins;

    plugins = map vendored (with nushellPlugins; [
      polars
      query
    ]);
  in {
    imports = [wlib.wrapperModules.nushell];

    package = nushell;

    wrapperImplementation = lib.mkForce "nix";
    flags."--config" = lib.mkForce null;
    flags."--env-config" = lib.mkForce null;
    runShell = [
      # bash
      ''
        case "$*" in
          "" | -l | --login | -i | --interactive)
            set -- --config=${config."config.nu".path} --env-config=${config."env.nu".path} "$@"
            ;;
        esac
      ''
    ];

    flags."--plugins" = "[${builtins.concatStringsSep ", " (map (p: "${p}/bin/${p.meta.mainProgram}") plugins)}]";

    "config.nu".content =
      # nu
      ''
        use ${./op.nu} *
        use ${./sql.nu} *

        source ${./prompt.nu}
        source ${./theme.nu}
        source ${zoxide-init}

        source ${inputs.nu-scripts}/custom-completions/git/git-completions.nu
        source ${inputs.nu-scripts}/custom-completions/jj/jj-completions.nu
        source ${inputs.nu-scripts}/custom-completions/just/just-completions.nu
        source ${inputs.nu-scripts}/custom-completions/nix/nix-completions.nu
        source ${inputs.nu-scripts}/custom-completions/podman/podman-completions.nu
        source ${inputs.nu-scripts}/custom-completions/ssh/ssh-completions.nu
        source ${inputs.nu-scripts}/custom-completions/zellij/zellij-completions.nu

        $env.config.hooks = {
          env_change: {
            PWD: ($env.config.hooks.env_change.PWD? | default [] | append { ||
              if (which direnv | is-empty) {
                  return
              }
              direnv export json | from json | default {} | load-env
            })
          }
        }

        start-zellij
      '';

    "env.nu".content =
      # nu
      ''
        $env.ZELLIJ_SOCKET_DIR = "/tmp/zellij"

        $env.config.completions.algorithm = "fuzzy"
        $env.config.edit_mode = "vi"
        $env.config.show_banner = false
      '';
  };

  flake.modules.nixos.nushell = {config, ...}: {
    imports = [wrappers.nushell.install];
    wrappers.nushell.enable = true;

    environment.shells = [config.wrappers.nushell.wrapper];
    users.users.${username}.shell = config.wrappers.nushell.wrapper;
  };
}

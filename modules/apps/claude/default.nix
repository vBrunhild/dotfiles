{config, ...}: let
  inherit (config.meta) dotfiles username;
  hm = config.flake.modules.homeManager;
  theme = import ./_theme.nix {inherit config;};
in {
  flake.modules.nixos.claude = {
    lib,
    pkgs,
    ...
  }: let
    claude-code = pkgs.claude-code.override {
      manifest = {
        version = "2.1.310";
        platforms = {
          "linux-x64" = {
            binary = "claude.zst";
            checksum = "sha256-kxTyj2eVRql4E/KRTE+2ChkIAe94KAX0e/GXMXzE/9I=";
          };
        };
      };
    };

    claude-wrapped = pkgs.symlinkJoin {
      inherit (claude-code) name meta;
      paths = [claude-code];
      nativeBuildInputs = [pkgs.makeBinaryWrapper];
      postBuild = ''
        wrapProgram $out/bin/claude --set TE_PYTHON ${lib.getExe pkgs.python3}
      '';
    };
  in {
    environment.systemPackages = [claude-wrapped];
    home-manager.users.${username}.imports = [hm.claude];
  };

  flake.modules.homeManager.claude = {
    lib,
    config,
    pkgs,
    ...
  }: let
    inherit (config.lib.file) mkOutOfStoreSymlink;
    claudePath = "${dotfiles}/modules/apps/claude";
    playwright-cli = pkgs.callPackage ../playwright-cli/_package.nix {};

    linkDirs = dir:
      ./${dir}
      |> builtins.readDir
      |> lib.filterAttrs (_: type: type == "directory")
      |> lib.mapAttrs' (name: _:
        lib.nameValuePair ".claude/skills/${name}" {
          source = mkOutOfStoreSymlink "${claudePath}/${dir}/${name}";
        });
  in {
    home.activation.claudeSettings = lib.hm.dag.entryAfter ["linkGeneration"] ''
      run mkdir -p ${config.home.homeDirectory}/.claude
      run ln -sfn ${claudePath}/settings.json ${config.home.homeDirectory}/.claude/settings.json
    '';

    home.file =
      {
        ".claude/themes/palette.json".text = builtins.toJSON theme;

        ".claude/scripts".source =
          mkOutOfStoreSymlink
          "${claudePath}/scripts";

        ".claude/skills/playwright-cli".source = "${playwright-cli.src}/skills/playwright-cli";
      }
      // linkDirs "skills"
      // linkDirs "plugins";
  };
}

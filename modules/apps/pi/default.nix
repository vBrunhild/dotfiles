{
  config,
  inputs,
  ...
}: let
  inherit (config.meta) dotfiles username;
  theme = import ./_theme.nix {inherit config;};
in {
  flake.modules.nixos.pi = {
    lib,
    pkgs,
    ...
  }: let
    pi = pkgs.pi-coding-agent;
    piPath = "${dotfiles}/modules/apps/pi";

    pi-wrapped = pkgs.symlinkJoin {
      inherit (pi) name meta;
      paths = [pi];
      nativeBuildInputs = [pkgs.makeBinaryWrapper];
      postBuild = ''
        wrapProgram $out/bin/pi --prefix PATH : ${lib.makeBinPath [pkgs.nodejs]}
      '';
    };

    skills =
      builtins.readDir ./skills
      |> lib.filterAttrs (_: type: type == "directory")
      |> lib.mapAttrs' (name: _:
        lib.nameValuePair ".pi/agent/skills/${name}" {source = "${piPath}/skills/${name}";});
  in {
    environment.systemPackages = [pi-wrapped];

    hjem.users.${username}.files =
      {
        ".pi/agent/settings.json".source = "${piPath}/settings.json";
        ".pi/agent/mcp.json".source = "${piPath}/mcp.json";
        ".pi/agent/APPEND_SYSTEM.md".source = "${piPath}/APPEND_SYSTEM.md";
        ".pi/agent/themes/palette.json".text = builtins.toJSON theme;
        ".pi/agent/skills/playwright-cli".source = "${pkgs.playwright-cli.src}/skills/playwright-cli";
        ".pi/agent/skills/open-code-review".source = "${pkgs.open-code-review.src}/skills/open-code-review";
        ".pi/agent/skills/open-code-review-delegate".source = "${pkgs.open-code-review.src}/skills/open-code-review-delegate";
      }
      // skills;

    # chisle hardcodes a footer badge, strip it after every install
    system.activationScripts.piChisleNoBadge = ''
      f=/home/${username}/.pi/agent/npm/node_modules/chisle/pi-extension/index.js
      [ -f "$f" ] && ${lib.getExe pkgs.gnused} -i "s|ctx.ui.setStatus('chisle', ctx.ui.theme.fg.*|ctx.ui.setStatus('chisle', undefined);|" "$f" || true
    '';
  };
}

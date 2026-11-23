{config, ...}: let
  inherit (config.meta) dotfiles username;
  hm = config.flake.modules.homeManager;
  theme = import ./_theme.nix {inherit config;};
in {
  flake.modules.nixos.pi = {
    lib,
    pkgs,
    ...
  }: let
    pi-coding-agent = pkgs.pi-coding-agent;

    hostModules = pkgs.runCommand "pi-host-modules" {} ''
      mkdir -p $out/@earendil-works/pi-coding-agent
      cd $out/@earendil-works/pi-coding-agent
      echo '{"name":"@earendil-works/pi-coding-agent","type":"module","exports":{".":"./index.js"}}' > package.json
      ln -s ${pi-coding-agent}/lib/node_modules/pi-monorepo/dist/index.js index.js
    '';

    pi-wrapped = pkgs.symlinkJoin {
      inherit (pi-coding-agent) name meta;
      paths = [pi-coding-agent];
      nativeBuildInputs = [pkgs.makeBinaryWrapper];
      postBuild = ''
        wrapProgram $out/bin/pi \
          --prefix NODE_PATH : ${hostModules} \
          --prefix PATH : ${lib.makeBinPath [pkgs.nodejs]}
      '';
    };
  in {
    environment.systemPackages = [pi-wrapped];
    home-manager.users.${username}.imports = [hm.pi];
  };

  flake.modules.homeManager.pi = {
    lib,
    config,
    pkgs,
    ...
  }: let
    inherit (config.lib.file) mkOutOfStoreSymlink;
    piPath = "${dotfiles}/modules/apps/pi";
    claudePath = "${dotfiles}/modules/apps/claude";
    playwright-cli = pkgs.callPackage ../playwright-cli/_package.nix {};

    subdirs = path:
      builtins.readDir path
      |> lib.filterAttrs (_: type: type == "directory")
      |> builtins.attrNames;

    linkSkill = dir: name:
      lib.nameValuePair ".pi/agent/skills/${name}" {
        source = mkOutOfStoreSymlink "${claudePath}/${dir}/${name}";
      };

    pluginSkills =
      subdirs ../claude/plugins
      |> lib.concatMap (plugin: let
        dir = "plugins/${plugin}/skills";
      in
        lib.optionals (builtins.pathExists ../claude/${dir})
        (map (linkSkill dir) (subdirs ../claude/${dir})));
  in {
    home.activation.piSettings = lib.hm.dag.entryAfter ["linkGeneration"] ''
      run mkdir -p ${config.home.homeDirectory}/.pi/agent
      run ln -sfn ${piPath}/settings.json ${config.home.homeDirectory}/.pi/agent/settings.json
      run ln -sfn ${piPath}/mcp.json ${config.home.homeDirectory}/.pi/agent/mcp.json
    '';

    # chisle hardcodes a footer badge, strip it after every (re)install
    home.activation.chisleNoBadge = lib.hm.dag.entryAfter ["piSettings"] ''
      f=${config.home.homeDirectory}/.pi/agent/npm/node_modules/chisle/pi-extension/index.js
      if [ -f "$f" ]; then
        run ${pkgs.gnused}/bin/sed -i "s|ctx.ui.setStatus('chisle', ctx.ui.theme.fg.*|ctx.ui.setStatus('chisle', undefined);|" "$f"
      fi
    '';

    home.file =
      {
        ".pi/agent/themes/palette.json".text = builtins.toJSON theme;

        ".pi/agent/skills/playwright-cli".source = "${playwright-cli.src}/skills/playwright-cli";
      }
      // (map (linkSkill "skills") (subdirs ../claude/skills) ++ pluginSkills |> builtins.listToAttrs);
  };
}

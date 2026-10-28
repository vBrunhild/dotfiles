{
  lib,
  buildNpmPackage,
  makeBinaryWrapper,
  nodejs,
  procps,
  src,
}:
buildNpmPackage {
  pname = "rea";
  version = (lib.importJSON "${src}/package.json").version;

  inherit src nodejs;

  npmDepsHash = "sha256-3WPXD+qm5WVfrTEvepKwX5RZBfbLBcPB0uDmKIx4MR8=";

  # tsrs ships a prebuilt native binary that cannot run on NixOS; use tsc.
  postPatch = ''
    substituteInPlace scripts/run-typescript.mjs \
      --replace-fail 'if (platform === "win32") return "typescript";' 'return "typescript";'
  '';

  npmBuildScript = "compile";
  # nixpkgs node is a patch release behind the declared engines range
  npmFlags = ["--engine-strict=false" "--ignore-scripts"];
  env.HUSKY = "0";

  nativeBuildInputs = [makeBinaryWrapper];

  postFixup = ''
    for bin in rea rea-agents; do
      wrapProgram $out/bin/$bin \
        --prefix PATH : ${lib.makeBinPath [nodejs procps]}
    done
  '';

  meta = {
    description = "MCP server for reverse engineering binaries, apps and runtime behavior";
    homepage = "https://github.com/morluto/rea";
    license = lib.licenses.mit;
    mainProgram = "rea";
  };
}

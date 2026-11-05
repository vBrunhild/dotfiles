{
  lib,
  stdenv,
  makeWrapper,
  nodejs_22,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  src,
}:
stdenv.mkDerivation (finalAttrs: {
  inherit src;

  pname = "dbhub";
  version = (lib.importJSON "${src}/package.json").version;

  pnpmWorkspaces = ["dbhub"];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src pnpmWorkspaces;
    pnpm = pnpm_10;
    fetcherVersion = 3;
    hash = "sha256-oRCIKi3QfvVJW4FvGvWdOCBaIRsLvuiycluC3VtpXnM=";
  };

  nativeBuildInputs = [nodejs_22 pnpmConfigHook pnpm_10 makeWrapper];

  env.CI = true;

  buildPhase = ''
    runHook preBuild
    pnpm --filter dbhub run build:backend
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    rm -rf node_modules
    pnpm --filter dbhub --offline --prod install

    mkdir -p $out/lib/dbhub
    mv package.json dist node_modules $out/lib/dbhub
    makeWrapper ${lib.getExe nodejs_22} $out/bin/dbhub \
      --add-flags $out/lib/dbhub/dist/index.js

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/dbhub \
      --run '[ -f dbhub.toml ] && set -- --config "$PWD/dbhub.toml" "$@"'
  '';

  meta = {
    description = "Token-efficient database MCP server for PostgreSQL, MySQL, MariaDB, SQL Server, Oracle and SQLite";
    homepage = "https://github.com/bytebase/dbhub";
    license = lib.licenses.mit;
    mainProgram = "dbhub";
  };
})

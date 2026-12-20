{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  bun,
  makeWrapper,
}:
let
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "Wqffles-com";
    repo = "discord-user-connector";
    rev = "cce193025cfc106971b178fc0d8d961a6d461e90";
    hash = "sha256-+IRqoeZ+2NBq9SsReDAJNXlCVeVWIymRuHfoaDFsPjE=";
  };

  nodeModules = stdenvNoCC.mkDerivation {
    pname = "discord-user-connector-node-modules";
    inherit version src;
    nativeBuildInputs = [ bun ];
    dontConfigure = true;
    buildPhase = ''
      export HOME=$TMPDIR
      bun install --frozen-lockfile --production --ignore-scripts --no-progress
    '';
    installPhase = "cp -r node_modules $out";
    dontFixup = true;
    outputHashMode = "recursive";
    outputHashAlgo = "sha256";
    outputHash = "sha256-peNq1Trli4yy1N6iGGmX199h15bftjkq/21PQYyxuck=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "discord-user-connector";
  inherit version src;
  nativeBuildInputs = [ makeWrapper ];
  dontBuild = true;
  installPhase = ''
    lib=$out/lib/discord-user-connector
    mkdir -p $lib $out/bin
    cp -r src package.json $lib/
    ln -s ${nodeModules} $lib/node_modules
    makeWrapper ${lib.getExe bun} $out/bin/discord-user-connector --add-flags "run $lib/src/index.ts"
  '';
  meta = {
    description = "Read-mostly Discord MCP server over a user token";
    homepage = "https://github.com/Wqffles-com/discord-user-connector";
    license = lib.licenses.mit;
    mainProgram = "discord-user-connector";
  };
}

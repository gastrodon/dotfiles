# Discord MCP server for claude, logged in as eva's user account (token from passage DISCORD_TOKEN).
{
  config,
  pkgs,
  lib,
  ...
}:
let
  launcher = pkgs.writeShellApplication {
    name = "discord-mcp";
    runtimeInputs = [
      pkgs.passage
      pkgs.coreutils
    ];
    text = ''
      DISCORD_TOKEN="$(passage show DISCORD_TOKEN | head -n1)"
      export DISCORD_TOKEN
      exec ${lib.getExe pkgs.discord-user-connector}
    '';
  };

  dropIn = (pkgs.formats.json { }).generate "discord.json" {
    mcpServers.discord = {
      command = lib.getExe launcher;
      env = {
        DISCORD_MCP_WRITE = "0";
        inherit (config.home.sessionVariables) PASSAGE_DIR PASSAGE_IDENTITIES_FILE;
      };
    };
  };
in
{
  home.packages = [
    (pkgs.runCommand "claude-discord-mcp" { } ''
      install -Dm444 ${dropIn} $out/share/claude/mcp.d/discord.json
    '')
  ];
}

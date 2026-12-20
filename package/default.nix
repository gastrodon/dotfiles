final: _prev: {
  sys = final.callPackage ./sys/package.nix { };
  rend = final.callPackage ./rend/package.nix { };
  claude-config-merge = final.callPackage ./claude-config-merge { };
  discord-user-connector = final.callPackage ./discord-user-connector { };
}

{
  steam,
  openssl,
  pkgsi686Linux,
  lib,
  millennium,
  extraPkgs ? (_: [ ]),
  extraLibraries ? (_: [ ]),
  extraEnv ? { },
  extraProfile ? "",
  ...
}@args:
let
  millenniumLibs = [
    millennium
    pkgsi686Linux.openssl
    openssl
  ];

  millenniumEnv = {
    # consumed by millennium internally.
    MILLENNIUM_RUNTIME_PATH = "${millennium}/lib/libmillennium_x86.so";
    # SteamRT3 client: the x64 proxy reads this first.
    MILLENNIUM_RUNTIME_PATH_X64 = "${millennium}/lib/libmillennium_x64.so";
  };

  millenniumProfile = ''
    # Steam's compatibility links point at its actual install, including private homes.
    if [ -d "$HOME/.private/Packages/Steam" ]; then
      millenniumSteamRoot="$(readlink -f "$HOME/.private/Packages/Steam")"
    elif [ -d "$HOME/.steam/root" ]; then
      millenniumSteamRoot="$(readlink -f "$HOME/.steam/root")"
    elif [ -d "$HOME/.steam/steam" ]; then
      millenniumSteamRoot="$(readlink -f "$HOME/.steam/steam")"
    else
      millenniumSteamRoot="''${XDG_DATA_HOME:-$HOME/.local/share}/Steam"
    fi
    mkdir -p "$millenniumSteamRoot/ubuntu12_32" "$millenniumSteamRoot/ubuntu12_64" "$millenniumSteamRoot/steamrt64"
    ln -sf ${millennium}/lib/libmillennium_bootstrap_x86.so "$millenniumSteamRoot/ubuntu12_32/libXtst.so.6"
    ln -sf ${millennium}/lib/libmillennium_bootstrap_hhx64.so "$millenniumSteamRoot/ubuntu12_64/libXtst.so.6"
    ln -sf ${millennium}/lib/libmillennium_bootstrap_x64.so "$millenniumSteamRoot/steamrt64/libXtst.so.6"
    unset millenniumSteamRoot
  '';

  upstreamArgs = removeAttrs args [
    "steam"
    "openssl"
    "pkgsi686Linux"
    "millennium"
  ];
in
steam.override (
  upstreamArgs
  // {
    extraPkgs      = pkgs: extraPkgs pkgs;
    extraLibraries = pkgs: millenniumLibs ++ (extraLibraries pkgs);
    extraEnv       = extraEnv // millenniumEnv;
    extraProfile   = millenniumProfile + "\n" + extraProfile;
  }
)

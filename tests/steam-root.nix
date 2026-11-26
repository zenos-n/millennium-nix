{ pkgs }:
let
  runtime = pkgs.emptyDirectory;
  wrapper = pkgs.callPackage ../steam.nix {
    steam.override = arguments: arguments;
    millennium = runtime;
  };
  profile = pkgs.writeText "millennium-profile.sh" wrapper.extraProfile;
in pkgs.runCommand "millennium-steam-root-check" { } ''
  check_links() {
    test "$(readlink "$1/ubuntu12_32/libXtst.so.6")" = "${runtime}/lib/libmillennium_bootstrap_x86.so"
    test "$(readlink "$1/ubuntu12_64/libXtst.so.6")" = "${runtime}/lib/libmillennium_bootstrap_hhx64.so"
    test "$(readlink "$1/steamrt64/libXtst.so.6")" = "${runtime}/lib/libmillennium_bootstrap_x64.so"
  }

  fixture="$TMPDIR/default"
  mkdir -p "$fixture"
  env -u XDG_DATA_HOME HOME="$fixture" bash ${profile}
  check_links "$fixture/.local/share/Steam"

  fixture="$TMPDIR/private"
  actual="$fixture/.private/Packages/Steam With Spaces"
  mkdir -p "$actual" "$fixture/.steam" "$fixture/.local/share/Steam"
  ln -s "$actual" "$fixture/.steam/root"
  env HOME="$fixture" XDG_DATA_HOME="$fixture/.private/Data" bash ${profile}
  check_links "$actual"
  test ! -e "$fixture/.local/share/Steam/steamrt64"

  fixture="$TMPDIR/private-priority"
  actual="$fixture/.private/Packages/Steam"
  mkdir -p "$actual" "$fixture/.steam" "$fixture/stale"
  ln -s "$fixture/stale" "$fixture/.steam/root"
  env HOME="$fixture" XDG_DATA_HOME="$fixture/.private/Data" bash ${profile}
  check_links "$actual"
  test ! -e "$fixture/stale/steamrt64"

  fixture="$TMPDIR/legacy"
  actual="$fixture/.private/Packages/Steam"
  mkdir -p "$actual" "$fixture/.steam"
  ln -s "$actual" "$fixture/.steam/steam"
  env HOME="$fixture" XDG_DATA_HOME="$fixture/.private/Data" bash ${profile}
  check_links "$actual"

  fixture="$TMPDIR/xdg"
  mkdir -p "$fixture"
  env HOME="$fixture" XDG_DATA_HOME="$fixture/.private/Data" bash ${profile}
  check_links "$fixture/.private/Data/Steam"
  test ! -e "$fixture/.local"
  touch "$out"
''

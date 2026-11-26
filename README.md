# Millennium Nix packaging

Nix-only adaptation of SteamClientHomebrew/Millennium packages/nix at
3b3702aa4838a22dbf7277dbd535d40499f26e4a (MIT). Runtime source stays upstream
3.6.3, and its complete dependency locks are preserved.

Fixes https://github.com/SteamClientHomebrew/Millennium/issues/934:
keep the network dependency output free of fixup and build steps. Build the TTC
Rollup output in the normal sandbox instead. Steam bootstrap placement follows the actual install root, prioritizing
ZenOS `.private/Packages/Steam` over compatibility/default paths. Header-only nlohmann_json dependency tests
are disabled to avoid compiling its large test suite during installation.

Build: `nix build .#millennium`

`nix build .#checks.x86_64-linux.steam-root` checks private-home precedence,
compatibility links, paths with spaces, and fresh/default XDG layouts.

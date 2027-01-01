{
  description = "Elixir";

  inputs.flake-utils.url = "github:numtide/flake-utils";
  # A release of the channel nixpkgs-unstable, nixpkgs-27.05pre1156100, of
  # 2026-12-31. It gives Erlang/OTP 29.2.1, Elixir 1.20.5, Node 24.24.0 and Zig
  # 0.16.0. docs/development/toolchain.md tells how to move the pin.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/2996381a2e5e795cb45c4fa0d24255d4684a71f1";

  outputs = { self, nixpkgs, flake-utils }@inputs:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config = { allowUnfree = true; };
        };
      in { devShell = import ./shell.nix { inherit pkgs nixpkgs; }; });
}

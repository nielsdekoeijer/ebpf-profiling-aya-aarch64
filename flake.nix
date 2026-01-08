# Copyright (C) 2018-2025 Bang & Olufsen A/S, Denmark
#
# SPDX-License-Identifier: LicenseRef-BnOProprietary

{
  description = "Development environment for aya.";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-25.05";
    utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, utils, }:
    utils.lib.eachSystem [
      "x86_64-linux"
      "i686-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ] (system:
      let
        # packages for the given system
        pkgs = import nixpkgs {
          inherit system;
          overlays = [ ];
        };
      in {
        # on `nix develop`
        devShells.default = pkgs.mkShell rec {
          nativeBuildInputs = [
            pkgs.rustup
            pkgs.llvmPackages_20.stdenv
            pkgs.stdenv.cc
            pkgs.pkgsCross.aarch64-multiplatform.stdenv.cc
          ];

          shellHook = ''
            export PS1="(dev) $PS1"
            export INSIDE_AWB_BENCH_DEVSHELL=1
            export LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath nativeBuildInputs}
            export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_MUSL_LINKER="${pkgs.lib.makeBinPath [ pkgs.pkgsCross.aarch64-multiplatform.stdenv.cc ]}/aarch64-unknown-linux-gnu-cc";
            export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_MUSL_RUNNER="qemu-aarch64";
          '';
        };
      });
}

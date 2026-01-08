#!/usr/bin/env bash
rustup toolchain install stable
rustup toolchain install nightly --component rust-src
rustup target add aarch64-unknown-linux-musl
cargo install bpf-linker

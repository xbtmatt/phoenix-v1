#!/usr/bin/env bash
set -euo pipefail

# macOS-only.
# Assumes you have Solana v1.14.9 extracted at: .toolchains/solana-1.14.9/solana-release/
# If you don't, install it first (example):
#   mkdir -p .toolchains/solana-1.14.9
#   curl -L -o solana.tar.bz2 https://github.com/solana-labs/solana/releases/download/v1.14.9/solana-release-aarch64-apple-darwin.tar.bz2
#   tar -xjf solana.tar.bz2 -C .toolchains/solana-1.14.9
#   rm solana.tar.bz2

ROOT="$(git rev-parse --show-toplevel 2>/dev/null || true)"
if [[ -z "$ROOT" ]]; then
  echo "ERROR: not in a git repo (git rev-parse --show-toplevel failed)" >&2
  exit 1
fi

SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"
export SDKROOT
export CFLAGS="-isysroot $SDKROOT"
export CC="$(xcrun -f clang)"

export PATH="$ROOT/.toolchains/solana-1.14.9/solana-release/bin:$PATH"

# Quick sanity check: this setup expects solana-cli 1.14.9.
SOLANA_VERSION="$(solana --version 2>/dev/null || true)"
if [[ "$SOLANA_VERSION" != solana-cli\ 1.14.9* ]]; then
  echo "ERROR: expected solana-cli 1.14.9, got: ${SOLANA_VERSION:-<not found>}" >&2
  echo "This will fail unless you're using the 1.14.9 toolchain from .toolchains/solana-1.14.9." >&2
  echo "See the comment at the top of this script for how to install/extract it." >&2
  exit 1
fi

exec cargo-test-sbf "$@"

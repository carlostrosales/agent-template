#!/bin/bash
# Setup script for the "nix" cloud environment at claude.ai/code (Environments > nix).
# Kept here so the environment is versioned and reproducible; paste it into the
# environment's Setup script field after changing it.
#
# Environment settings that go with it:
#   Network access: Limited, "Allow package managers" checked
#   Allowed domains: install.determinate.systems, *.determinate.systems,
#                    cache.nixos.org, cache.flakehub.com
#
# The Anthropic cloud image already ships Nix (found 2026-12-20), and the
# Determinate installer refuses to install over it, so install only if missing.
set -euo pipefail
if [ ! -x /nix/var/nix/profiles/default/bin/nix ]; then
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install linux --init none --no-confirm
fi
ln -sf /nix/var/nix/profiles/default/bin/nix /usr/local/bin/nix
nix --version

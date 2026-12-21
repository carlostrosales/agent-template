#!/usr/bin/env bash
# Report which required tools are on PATH.
for t in nix direnv just jq; do
  if command -v "$t" >/dev/null; then echo "OK      $t"; else echo "MISSING $t"; fi
done

#!/usr/bin/env bash
# Takes a fresh Mac from nothing to a built nix-darwin config.
# Run this once. After it finishes, use ./rebuild.sh for every later change.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

echo "==> Step 1: Determinate Nix"
if command -v nix >/dev/null 2>&1; then
  echo "    nix already installed, skipping"
else
  curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix \
    | sh -s -- install --no-confirm
  # shellcheck disable=SC1091
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

echo "==> Step 2: symlink this repo to ~/.dotfiles"
# home.nix resolves its mkOutOfStoreSymlink paths through ~/.dotfiles, so this
# has to exist before the first switch or the build will fail to find them.
ln -sfn "$DIR" ~/.dotfiles

echo "==> Step 3: personalize the configured username"
# Do this before any sudo call: sudo resets $USER to root, so whoami has to
# run as the real interactive user first.
REAL_USER="$(whoami)"
FLAKE_USER="$(sed -nE 's/^[[:space:]]*user = "([^"]+)";.*/\1/p' "$DIR/flake.nix" | head -n1)"
if [ -z "$FLAKE_USER" ]; then
  echo "    Could not find the single \"user = \" line in flake.nix."
  echo "    Edit flake.nix yourself before continuing."
  exit 1
elif [ "$FLAKE_USER" != "$REAL_USER" ]; then
  echo "    flake.nix is configured for user \"$FLAKE_USER\", but you are \"$REAL_USER\"."
  read -r -p "    Rewrite flake.nix's \"user = \" line to \"$REAL_USER\"? [y/N] " REPLY
  if [ "$REPLY" = "y" ] || [ "$REPLY" = "Y" ]; then
    sed -i '' -E "s/^([[:space:]]*user = \")[^\"]+(\";.*)/\1${REAL_USER}\2/" "$DIR/flake.nix"
    echo "    Updated. Review the change with: git diff flake.nix"
  else
    echo "    Skipped. Edit the single \"user = \" line in flake.nix yourself before continuing."
    exit 1
  fi
else
  echo "    flake.nix already matches \"$REAL_USER\", nothing to do."
fi

echo "==> Step 4: first darwin-rebuild switch (pinned to nix-darwin-26.05)"
# darwin-rebuild doesn't exist yet on a fresh machine, so run it straight
# from the flake this once. After this, rebuild.sh works normally.
# This fetches the darwin-rebuild tool from the nix-darwin-26.05 release branch,
# not the exact flake.lock revision. The system config it applies is still pinned
# by this repo's flake.lock.
# sudo resets PATH to a secure default that excludes /nix/.../bin, so a
# freshly installed `nix` would not be found under sudo even though it's
# on PATH here. Resolve the absolute path first and invoke that instead.
NIX_BIN="$(command -v nix)"
# "mac" is the flake host label - if you renamed it, change it in flake.nix
# and rebuild.sh too.
sudo "$NIX_BIN" run github:nix-darwin/nix-darwin/nix-darwin-26.05#darwin-rebuild -- \
  switch --flake ~/.dotfiles#mac
# If this still fails with "nix: command not found", open a new terminal
# (Determinate adds nix to new shells' PATH) and re-run ./bootstrap.sh.

echo "==> Step 5: herdr's Claude Code integration"
# herdr reports each pane's agent session to its own server through a hook it
# installs at ~/.claude/hooks/herdr-agent-state.sh, plus a SessionStart entry
# in ~/.claude/settings.json. Neither is in this repo: herdr owns the script
# and overwrites it whenever the integration version moves, and it writes the
# absolute path for whichever user installs it. config.toml sets
# onboarding = false, so herdr never offers to do this on its own.
# The switch above installed herdr via Homebrew, but /opt/homebrew/bin only
# reaches new shells (via brew shellenv in /etc/zshrc), not this one.
HERDR_BIN="$(command -v herdr || true)"
[ -n "$HERDR_BIN" ] || HERDR_BIN=/opt/homebrew/bin/herdr
if [ -x "$HERDR_BIN" ]; then
  # Non-fatal: a missing agent panel is not worth failing the whole bootstrap.
  "$HERDR_BIN" integration install claude || \
    echo "    Failed. Run it yourself later: herdr integration install claude"
  # Other agents herdr can wire up, once their config dirs exist:
  #   herdr integration install codex
  #   herdr integration install opencode
  # `herdr integration status` lists all of them and flags outdated ones;
  # re-run the install after any herdr upgrade that bumps the version.
else
  echo "    herdr not found, skipping. Run later: herdr integration install claude"
fi

echo "==> Step 6: default Rust toolchain"
# Homebrew installs the rustup *launcher*; it ships no toolchain, so a fresh
# machine has rustup but no rustc or cargo until a toolchain is pulled down.
# rustup is keg-only (it conflicts with the rust formula), so unlike herdr its
# bin is NOT symlinked into /opt/homebrew/bin - home.nix puts the keg path on
# PATH for zsh, which does not help this bash script.
RUSTUP_BIN="$(command -v rustup || true)"
[ -n "$RUSTUP_BIN" ] || RUSTUP_BIN=/opt/homebrew/opt/rustup/bin/rustup
if [ -x "$RUSTUP_BIN" ]; then
  # Downloads a few hundred MB. Non-fatal: Rust is not needed to have a
  # working machine, and rustup can be re-run at any time.
  "$RUSTUP_BIN" default stable || \
    echo "    Failed. Run it yourself later: rustup default stable"
  # Per-project toolchains belong in that project's rust-toolchain.toml, not
  # here: rustup reads it and installs the pinned version on first cargo run.
  # The machine this repo came from also carried nightly-2026-04-29; whatever
  # needed it was never recorded, so it is deliberately not installed here.
else
  echo "    rustup not found, skipping. Run later: rustup default stable"
fi

echo "==> Done. Use ./rebuild.sh for future changes."

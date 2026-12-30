#!/usr/bin/env bash
# 0atman's rebuild script that commits on a successful build (from https://gist.github.com/0atman/1a5133b842f929ba4c1e195ee67599d5)
set -euo pipefail
IFS=$'\n\t'

forceFlag=false;
for arg; do
    if [[ $arg == "-f" || $arg == "--force" ]]; then
        forceFlag=true;
    fi
done

# cd to your config dir
pushd ~/dotfiles/nixos/

# Early return if no changes were detected (https://stackoverflow.com/questions/3878624/how-do-i-programmatically-determine-if-there-are-uncommitted-changes)
# Skip the check if --force or -f is present.
if [[ -z "$(git status -s)" && $forceFlag == false ]]; then
    echo "No changes detected, exiting."
    popd
    exit 0
fi

# Autoformat your nix files
treefmt || (echo "formatting failed!" && exit 1)
echo ""

# Shows your changes
git diff -U0

echo "NixOS Rebuilding..."

# Rebuild, output simplified errors, log tracebacks
sudo -v
script -q -e -c "sudo nixos-rebuild switch --flake ~/dotfiles/nixos/#nixos" nixos-switch.log || {
  grep --color -i error nixos-switch.log
  exit 1
}

# Get current generation metadata
current=$(nixos-rebuild list-generations --json | jq '.[] | select (.current == true) | "\(.generation) \(.date) \(.nixosVersion) \(.kernelVersion)"')

# Commit all changes witih the generation metadata
git commit -am "filo@nixos-laptop $current"
git push

# Back to where you were
popd

# Notify all OK!
notify-send -e "NixOS Rebuilt OK!" --icon=software-update-available

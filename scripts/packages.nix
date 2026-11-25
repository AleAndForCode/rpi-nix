# Evaluate the checkout directly so nix-update sees its edits between passes.
{ }:
(builtins.getFlake (toString ../.)).packages.${builtins.currentSystem}

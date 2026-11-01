update:
	nixos-rebuild --max-jobs 4 switch --flake .#nixos

upgrade:
	nix flake update
	nixos-rebuild --max-jobs 4 switch --flake .#nixos

update-bootloader: update
	nixos-rebuild --install-bootloader boot --flake .#nixos

clean:
	nix-collect-garbage
	nix-env --delete-generations +3

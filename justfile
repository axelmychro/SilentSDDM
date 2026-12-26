#!/usr/bin/env -S just --justfile

default: refresh

refresh-git:
    git reset
    git add --all
refresh:
    just --fmt
    nix flake check
    nix fmt
    just refresh-git

update-flake:
    nix flake update
    just refresh-git

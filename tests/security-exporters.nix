{ pkgs, ... }:
pkgs.runCommand "security-exporters-stub" { } "touch $out"

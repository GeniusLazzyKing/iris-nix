{ pkgs, ... }:
pkgs.runCommand "security-preservation-etc-stub" { } "touch $out"

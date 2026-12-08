{ pkgs, ... }:
pkgs.runCommand "security-auditd-stub" { } "touch $out"

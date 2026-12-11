# =============================================================================
# I.R.I.S NIX — x86_64-linux 架构自动扫描与汇总
# =============================================================================
#
# 文件用途:
#   使用 haumea 自动扫描 ./src 目录下的所有主机与虚拟机配置，
#   将其统一汇总后交由上层 outputs/default.nix 分发。
#
# 系统定位:
#   iris-nix 仓库的架构级配置入口，由 outputs/default.nix 按芯片类型导入。
#
# =============================================================================

{
  lib,
  inputs,
  ...
}@args:

let
  # 从外部依赖包裹里拎出自动扫描工具 haumea
  inherit (inputs) haumea;

  # 自动扫描 ./src 文件夹里的所有 .nix 文件，并把整个 args 包裹递给它们
  data = haumea.lib.load {
    src = ./src;
    inputs = args;
  };

  # 撕掉外层的文件名标签，把各台主机/虚拟机交上来的盒子排成托盘
  dataWithoutPaths = builtins.attrValues data;

  # 批量合并所有机器的系统配置与远程部署配置（缺项用空盒子保底）
  outputs = {
    nixosConfigurations = lib.attrsets.mergeAttrsList (
      map (it: it.nixosConfigurations or { }) dataWithoutPaths
    );
    colmena = lib.attrsets.mergeAttrsList (
      map (it: it.colmena or { }) dataWithoutPaths
    );
  };
in
outputs
// {
  # 保留原始扫描结果，方便以后排查哪台机器没被扫进来
  inherit data;
}

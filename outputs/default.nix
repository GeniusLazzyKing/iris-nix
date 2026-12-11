# =============================================================================
# I.R.I.S NIX — Flake 输出路由模块
# =============================================================================
#
# 文件用途:
#   声明并组装 Flake 的全部构建输出（如各主机的 NixOS 系统配置入口），
#   将输出逻辑与根入口的依赖声明彻底解耦。
#
# 系统定位:
#   iris-nix 仓库的构建输出子模块，由根目录 flake.nix 的 outputs 引入；
#   负责管理与分发各设备节点的系统配置。
#
# =============================================================================

{
  self,
  nixpkgs,
  ...
}@inputs:

let
  # ==========================================
  # 1. 基础工具与全局常量
  # ==========================================

  # --- 官方标准库简写 ---
  # 将 inputs.nixpkgs.lib 拎出来，本文件内可直接写 lib
  inherit (inputs.nixpkgs) lib;

  # --- 自定义工具箱与全局常量 ---
  # 导入公共函数库（预留占位）与多机共享数据（预留占位）
  mylib = import ../lib { inherit lib; };
  myvars = import ../vars { inherit lib; };

  # ==========================================
  # 2. 下发参数封装
  # ==========================================

  # --- 额外参数打包机（specialArgs） ---
  # 将外部依赖 inputs 与自定义工具/常量合并，供各主机配置直接取用
  genSpecialArgs =
    system:
    inputs
    // {
      inherit mylib myvars;
    };

  # --- 子目录公共材料包 ---
  # 打包各架构子文件夹都会用到的通用依赖与工具，避免重复书写
  args = {
    inherit
      inputs
      lib
      mylib
      myvars
      genSpecialArgs
      ;
  };

  # ==========================================
  # 3. 多架构主机收集与汇总（预留路由）
  # ==========================================

  # --- 按芯片架构导入子配置 ---
  # 往公共材料包塞入对应芯片型号，递给各架构文件夹读取主机清单
  nixosSystems = {
    x86_64-linux = import ./x86_64-linux (args // { system = "x86_64-linux"; });
  };

  # --- 剥离架构外层标签 ---
  # 撕掉外层的芯片标签，将各架构交上来的结果排成一排
  nixosSystemValues = builtins.attrValues nixosSystems;

  # --- 汇总全部主机配置 ---
  # 逐个拆出 nixosConfigurations（空目录则用空盒子保底），全部合并为一个总盒子
  nixosConfigurations = lib.attrsets.mergeAttrsList (
    map (it: it.nixosConfigurations or { }) nixosSystemValues
  );
in
{
  # ==========================================
  # 1. 主机系统配置（nixosConfigurations）
  # ==========================================

  # 直接交出上方自动收集并汇总好的全部主机配置
  inherit nixosConfigurations;
}

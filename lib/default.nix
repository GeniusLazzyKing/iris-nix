# =============================================================================
# I.R.I.S NIX — 公共工具函数库（mylib）
# =============================================================================
#
# 文件用途:
#   封装跨模块复用的构建工厂与纯 Nix 辅助函数（系统组装、路径拼接、目录扫描），
#   减少各主机与子模块中的重复代码。
#
# 系统定位:
#   iris-nix 仓库的工厂与工具层，由 outputs/default.nix 导入并命名为 mylib，
#   再通过 specialArgs 分发给全仓所有配置模块使用。
#
# =============================================================================

{ lib, ... }:
{
  # ==========================================
  # 1. 系统构建工厂（mylib.nixosSystem）
  # ==========================================

  # 导入封装好的 NixOS + Home Manager 联动构建函数，供 outputs/<架构>/src/*.nix 调用
  nixosSystem = import ./nixosSystem.nix;
  # ==========================================
  # 2. 路径拼接与目录自动扫描工具
  # ==========================================

  # --- 仓库根目录路径拼接器（mylib.relativeToRoot） ---
  # 投进一段从仓库根目录起算的相对路径字符串（如 "modules/base"），
  # 自动拼接出完整的绝对路径，免去在深层子目录里手动数 ../
  relativeToRoot = lib.path.append ../.;

  # --- 同级目录自动扫描器（mylib.scanPaths） ---
  # 读取指定文件夹下的全部条目，筛选出所有子文件夹以及其他 .nix 文件
  # （自动跳过当前目录自身的 default.nix，防止无限循环导入），返回完整路径列表
  scanPaths =
    path:
    builtins.map (f: (path + "/${f}")) (
      builtins.attrNames (
        lib.attrsets.filterAttrs (
          path: _type:
          (_type == "directory") # include directories
          || (
            (path != "default.nix") # ignore default.nix
            && (lib.strings.hasSuffix ".nix" path) # include .nix files
          )
        ) (builtins.readDir path)
      )
    );
}

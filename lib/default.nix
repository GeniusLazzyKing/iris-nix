# =============================================================================
# I.R.I.S NIX — 公共工具函数库
# =============================================================================
#
# 文件用途:
#   封装跨模块复用的纯 Nix 辅助函数（如路径拼接、模块加载等），减少重复代码。
#
# 系统定位:
#   iris-nix 仓库的工厂与工具层，由 outputs/default.nix 导入并命名为 mylib。
#
# =============================================================================

{ lib, ... }:

{
  # --- 仓库根目录路径拼接器 ---
  # 投进一段从仓库根目录起算的文件名文字，自动拼出完整路径，免去手数 ../
  relativeToRoot = lib.path.append ../.;

  # --- 同级目录自动扫描器 ---
  # 自动找出指定文件夹下所有的子文件夹和其他 .nix 文件（自动跳过自己 default.nix）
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

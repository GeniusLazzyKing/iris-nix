# I.R.I.S NIX — Nix 语法与命令速查手册

> 定位：`~/iris-nix` 仓库自用速查笔记（纯大白话版），覆盖目前走通多机路由用到的全部基础语法、拆文件规矩与常用终端命令。

---

## 1. 基础积木（形状与符号）

| 写法 / 符号 | 大白话含义 | 仓库里的例子 |
| :--- | :--- | :--- |
| `{ 标签 = 值; }` | **贴了标签的收纳盒**。每写完一条，结尾必须加分号 `;` 封口。 | `{ system = "x86_64-linux"; }` |
| `[ ... ]` | **排成一排的托盘**。不贴标签，各项之间用**空格或换行**隔开（不用逗号、不用分号）。 | `modules = [ ../../configuration.nix ];` |
| `# 文字` | **给人看的注释便签**。Nix 读到 `#` 后面的内容会整行跳过。 | `# 主机核心系统配置模块` |
| 点号 `.` | **一层层往盒子里翻抽屉**。 | `inputs.nixpkgs.lib` |
| `(...)` | **强制先后顺序**。命令 Nix 先把括号里的算完、捆成一整份，再交给外面。 | `import ./x86_64-linux (args // { system = "x86_64-linux"; })` |

---

## 2. 拆文件与传包裹（模块化核心）

| 写法 / 符号 | 大白话含义 | 仓库里的例子 |
| :--- | :--- | :--- |
| `let ... in ...` | **备料区与出餐口**。`let` 里准备的材料只在本文件生效；`in` 后面才是最终交出的成品。 | `outputs/default.nix` 上半截备料，下半截交出成品 |
| `inherit 名字;` | **同名照搬**。直接把外面同名的东西装进当前盒子，省去 `system = system;`。 | `inherit system;` / `inherit nixosConfigurations;` |
| `inherit (大盒子) 名字;` | **从深层盒子拎出来当简写**。本文件内以后可直接写短名字。 | `inherit (inputs.nixpkgs) lib;` |
| `左盒子 // 右盒子` | **合并两个收纳盒**。倒进同一个新盒子；标签重名时，**右边后进来的赶走左边原来的**。 | `inputs // { inherit mylib myvars; }` |
| `输入: 输出` | **投币机器**。冒号左边是投币口（收进来的材料），右边是出货口（加工吐出的成品）。 | `genSpecialArgs = system: inputs // { ... };` |
| `{ a, b, ... }:` | **文件开头拆包裹**。只挑写出来的几样；末尾 `...` 表示包裹里剩下的先不用、别报错。 | `{ lib, system, genSpecialArgs, ... }:` |
| `@名字` | **给整个大包裹贴总外号**。拆出部分内容的同时，保留整包原样方便往下传。 | `{ self, nixpkgs, ... }@inputs:` |
| `import 路径` | **打开另一个文件拿成品**。路径指向文件夹时，自动打开里面的 `default.nix`。 | `import ../lib { inherit lib; }` |
| `./` 与 `../` | **相对路标**。`./` 当前目录；`../` 退回上一层；`../../` 连退两层。 | `./x86_64-linux`、`../../configuration.nix` |
| `specialArgs` | **NixOS 规定的额外快递箱**。把自定义材料（`inputs`、`mylib`、`myvars`）递给主机配置。 | `specialArgs = genSpecialArgs system;` |

---

## 3. 多机自动汇总流水线（`outputs/default.nix` 三步曲）

把各架构子文件夹交上来的套娃盒子，拆包合并成一个总 `nixosConfigurations`：

1. **撕外层标签，排成托盘**：`builtins.attrValues nixosSystems`
   * `builtins` 是 Nix 自带的免引入工具包；`attrValues` 撕掉 `x86_64-linux` 等外层标签，只留里面的盒子放进 `[ ... ]`。
2. **流水线挨个拆包**：`map (it: it.nixosConfigurations or { }) nixosSystemValues`
   * `map` 把托盘里的盒子逐个拿起来（手里当前这个临时叫 `it`），掏出 `nixosConfigurations` 后按原数量放回。
   * `or { }` 是**防报错保底垫**：遇到预留空目录摸了个空时，交一个无害空盒子 `{ }` 顶上，不报错。
3. **批量倒进同一个大盒子**：`lib.attrsets.mergeAttrsList (...)`
   * 相当于批量版 `//`，把托盘里排成一排的所有盒子一次性倒进同一个大盒子里。

---

## 4. 常用终端命令

### NixOS 与 Flake

```bash
# 无损体检：检查语法和路径有没有写错（完全不碰当前系统）
nix flake check

# 查看成品清单：树状列出仓库最终交出的配置名（如 crimson-niri）
nix flake show

# 正式构建并切换生效
sudo nixos-rebuild switch --flake ~/iris-nix#crimson-niri

# 自动整理排版（配置了 formatter 时可用）
nix fmt
```

### 配合 Flake 必用的 Git 命令

```bash
# 查看改了哪些文件、有没有漏登记的新文件
git status

# 纳入追踪（重要：Flake 只认 git add 过的新文件）
git add 路径/文件名

# 提交存档（提交后可消除 "Git tree is dirty" 黄色提示）
git commit -m "类型(模块): 简短说明"
```

---

## 5. 五条避坑铁律

1. **新建文件必先 `git add`**：没加入 Git 追踪的新文件，Flake 会直接当它不存在并报错。
2. **分号看括号**：大括号 `{ ... }` 里每条结尾都要 `;`；方括号 `[ ... ]` 里用空格或换行隔开，**不要加逗号或分号**。
3. **`import` 传合并盒子必须套 `(...)`**：防止 Nix 急性子只把 `//` 左边的一半送进文件夹。
4. **双斜杠 `//` 右盖左**：两个盒子有同名标签时，永远以右边为准。
5. **`let` 和 `inherit` 只管本文件**：换到子文件时，必须通过传包裹递进去，子文件顶部再拆出来用。

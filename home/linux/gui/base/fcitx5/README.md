# I.R.I.S NIX — Linux 桌面输入法

`home/linux/gui.nix` 导入 `./gui` 后，两级 `default.nix` 通过 `mylib.scanPaths`
加载本模块。Home Manager 启用 Fcitx5 的 Wayland 前端，并通过图形会话启动用户服务。

| 配置文件                               | 用途                                                |
| -------------------------------------- | --------------------------------------------------- |
| `~/.config/fcitx5/profile`             | 保留美式键盘和 Rime 两项，激活输入法时默认选择 Rime |
| `~/.config/fcitx5/config`              | 清空备用切换键，启用行内预编辑                      |
| `~/.config/fcitx5/conf/rime.conf`      | 将未确认的拼音显示在正文光标处                      |
| `~/.config/fcitx5/conf/classicui.conf` | 使用 Gruvbox 深色候选窗口                           |

Fcitx5 运行时可能改写输入法配置。重新应用配置时，Home Manager 会用仓库版本覆盖它们。
需要长期保留的修改请写入同级的 `profile` 或 `default.nix`。

## 候选窗口与行内预编辑

`default.nix` 固定 [ayamir/fcitx5-gruvbox](https://github.com/ayamir/fcitx5-gruvbox) 的版本，
仅将 `Gruvbox-Dark` 目录部署到 `~/.local/share/fcitx5/themes/Gruvbox-Dark/`。

在支持行内预编辑的应用中，拼音随正文光标显示，空格确认后才会写入汉字。
应用不支持行内预编辑时，拼音会显示在候选词上方。

## 切换与检查

- Ctrl + 空格在美式键盘和 Rime 之间切换。
- 选中 Rime 后，单击左 Shift 切换中英文，右 Shift 保留普通修饰键行为。详见
  [微软双拼配置](../../../../base/gui/rime/)。
- 在 Niri 会话中使用 `systemctl --user status fcitx5-daemon` 检查服务，
  使用 `fcitx5-remote -n` 查看当前输入法。

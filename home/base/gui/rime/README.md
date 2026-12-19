# I.R.I.S NIX — Rime 微软双拼

`default.nix` 将官方 Rime 数据包接入 Fcitx5。Home Manager 只管理
`~/.local/share/fcitx5/rime/` 下的两个补丁，个人词频与学习记录由 Rime 自行维护。

| 文件 | 用途 |
| --- | --- |
| `default.custom.yaml` | 方案菜单仅保留微软双拼（`double_pinyin_mspy`） |
| `double_pinyin_mspy.custom.yaml` | 设置简体、半角、快捷键和直角引号 |

## 输入与切换

选中 Rime 后，输入 `nihk` 可查找「你好」，输入 `bzj;` 可查找「北京」。微软双拼用分号键输入韵母 `ing`。

| 按键 | 中文输入时的行为 |
| --- | --- |
| 右 Shift | 提交尚未转换的编码，切换 Rime 中英文模式 |
| 左 Shift | 保留普通修饰键行为 |
| Ctrl + J | 切换简体与繁体 |
| Ctrl + . | 切换中文与英文标点 |
| Shift + 空格 | 恢复半角，避免误切到全角 |
| `[ ]`、`{ }` | 使用中文标点时，优先给出「」与『』 |

## 更新配置

修改补丁后，先应用 Home Manager 配置，再从 Fcitx5 的 Rime 菜单选择「重新部署」。
若仍读到旧方案，退出输入法后可将用户目录中的 `build/` 移到备份位置，再启动并重新部署。
保留 `*.userdb` 目录，里面存放着学习记录。

# T430 和 UV 的本机代理

两台机器各自运行 Mihomo。UV 启用时从 T430 加密复制了一份私有源。此后两边各自更新订阅，
修改一台机器的 `sources.yaml` 不会自动同步到另一台。

私有源的备份与换机恢复见[密钥与订阅](../../../../../secrets/README.md)。在仓库根目录运行
`just mihomo-backup` 加密备份，`just mihomo-restore` 恢复已有备份。恢复后仍需重新生成配置。

沿用
[参考仓库的 Mihomo 模块](https://github.com/ryan4yin/nix-config/tree/43ff25c795ab756587ece6133704e50ce1377355/modules/nixos/desktop/networking/mihomo)，见
[MIT 许可](../../../../../docs/ryan4yin-LICENSE.txt)。本机仅使用 Linux 原生核心、TUN、systemd-resolved 和本地面板，未启用局域网网关。

`~/.config/mihomo/sources.yaml` 保存订阅和面板密钥，`config.yaml`
由生成器写入。目录权限应为 0700，两份文件均为 0600。请勿将它们放进仓库或 Nix
store。首次迁移到新机器时，先在本机按 `sources.example.yaml` 准备私有源。

修改订阅后，在仓库根目录执行以下命令。检查成功后重启服务会短暂中断网络。

```sh
nix shell --inputs-from . nixpkgs#just nixpkgs#nushell -c just mihomo-gen
sudo systemctl restart mihomo
systemctl is-active mihomo systemd-resolved
curl -q --noproxy '*' -sS -o /dev/null -w '%{http_code}\n' https://www.gstatic.com/generate_204
```

正常返回 204。面板在
[本机 9090 端口](http://127.0.0.1:9090/ui/)，HTTP 和 SOCKS 混合端口为 127.0.0.1:7897。旧会话可能保留迁移前的代理环境变量，注销后重新登录可清除。

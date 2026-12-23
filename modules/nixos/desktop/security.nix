# I.R.I.S NIX — 桌面登录密钥环
{ ... }:
{
  # Niri 已启用 GNOME Keyring。登录时解锁，修改登录密码时同步更新密钥环。
  security.pam.services.greetd.enableGnomeKeyring = true;
  security.pam.services.passwd.enableGnomeKeyring = true;
}

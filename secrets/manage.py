"""IRIS 桌面服务密钥和 Mihomo 私有源。所有密码操作交给 ragenix 和 age。"""

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

HOME = Path.home()
VAULT = HOME / "codes/iris-secrets"
KEYS = VAULT / "recipients"
ADMIN = HOME / ".ssh/iris-age.key"
SOURCE = HOME / ".config/mihomo/sources.yaml"
SUB = VAULT / "dotfiles/mihomo/sources.yaml.age"
DESKTOP = VAULT / "desktop"
HOSTS = {"crimson-niri": "crimson", "uv-niri": "iris-uv"}
NAME = re.compile(r"[a-z0-9][a-z0-9_-]*")
IGNORE = """*
!/.gitignore
!/recipients/
!/recipients/*.pub
!/desktop/
!/desktop/*.age
!/dotfiles/
!/dotfiles/mihomo/
!/dotfiles/mihomo/sources.yaml.age
"""


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def run(*args, **kwargs):
    return subprocess.run(args, check=True, **kwargs)


def output(*args, **kwargs):
    return run(*args, stdout=subprocess.PIPE, **kwargs).stdout


def private_dir(path):
    require(not path.is_symlink(), f"拒绝使用符号链接目录 {path}")
    path.mkdir(mode=0o700, parents=True, exist_ok=True)
    st = path.stat()
    require(st.st_uid == os.getuid() and not st.st_mode & 0o077,
            f"请检查目录所有者并将权限设为 0700：{path}")


def regular(path):
    require(path.is_file() and not path.is_symlink() and path.stat().st_size > 0,
            f"缺少普通文件或文件为空：{path}")


def put(path, data):
    require(not path.is_symlink(), f"拒绝覆盖符号链接 {path}")
    with tempfile.TemporaryDirectory(dir=path.parent) as tmp:
        new = Path(tmp) / "new"
        new.write_bytes(data)
        new.chmod(0o600)
        new.replace(path)


def public_key(path):
    regular(path)
    text = path.read_text().strip()
    require(re.fullmatch(r"age1[a-z0-9]{58}|ssh-ed25519 [A-Za-z0-9+/=]+(?: [^\n]*)?", text),
            f"需要 age X25519 或 SSH Ed25519 公钥：{path}")
    text = " ".join(text.split()[:2])
    run("age", "-r", text, input=b"", stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return text


def recipients():
    required = {"admin.pub", "recovery.pub"}
    files = sorted(KEYS.glob("*.pub"))
    require(required <= {p.name for p in files}, "请先用 init 登记管理员和离线恢复公钥")
    allowed = required | {host + ".pub" for host in HOSTS.values()}
    require(all(p.name in allowed for p in files), "发现未识别的接收者，请检查 recipients 目录")
    keys = [public_key(p) for p in files]
    require(len(keys) == len(set(keys)), "管理员、主机和恢复公钥不得重复")
    return keys


def generate(path):
    require(not path.is_symlink() and not path.exists(), "密钥文件已存在，拒绝覆盖")
    # 与 ragenix 的原生 age 身份格式兼容。
    run("age-keygen", "-pq=false", "-o", path, stderr=subprocess.DEVNULL)
    return output("age-keygen", "-y", path)


def recovery_key(directory):
    require(directory.is_mount() and not directory.is_symlink() and directory.resolve() != Path("/"),
            "请指定已挂载的离线介质根目录")
    require(not directory.resolve().is_relative_to(HOME.resolve()), "恢复私钥请另存，不放在用户目录")
    require(not directory.resolve().is_relative_to(Path.cwd().resolve()), "恢复私钥请放在仓库之外")
    path = directory / "iris-recovery.agekey"
    pub = directory / "iris-recovery.pub"
    require(not pub.exists() and not pub.is_symlink(), "已有恢复公钥，拒绝覆盖")
    put(pub, generate(path))
    print("已生成 iris-recovery.agekey 和 iris-recovery.pub。恢复私钥只留在离线介质。")


def setup(recovery):
    private_dir(VAULT)
    if not (VAULT / ".git").exists():
        require(not any(VAULT.iterdir()), "目标目录非空，请先检查")
        run("git", "init", "-q", "-b", "main", VAULT)
    for directory in (KEYS, DESKTOP, SUB.parent.parent, SUB.parent):
        private_dir(directory)
    if not (VAULT / ".gitignore").exists():
        put(VAULT / ".gitignore", IGNORE.encode())
    if recovery is None:
        print("私库目录已准备好。请用 init <离线恢复公钥路径> 完成初始化。")
        return
    pub = public_key(recovery)
    private_dir(ADMIN.parent)
    if not ADMIN.exists():
        require(not (KEYS / "admin.pub").exists(),
                "已有管理员公钥，先从安全备份恢复身份或按说明轮换管理员")
        generate(ADMIN)
    regular(ADMIN)
    admin = output("age-keygen", "-y", ADMIN).decode().strip()
    require(admin != pub, "必须使用独立的离线恢复密钥")
    for name, key in (("admin", admin), ("recovery", pub)):
        path = KEYS / (name + ".pub")
        if path.exists():
            require(public_key(path) == key, f"已有不同的 {name} 公钥，拒绝替换")
        else:
            put(path, (key + "\n").encode())
    print("已登记管理员和恢复公钥。用 enroll 登记需要解密的主机。")


def decrypt(path, identity):
    regular(path)
    return output("age", "-d", "-i", identity, path)


def encrypted(data, keys):
    require(data.strip(), "拒绝用空文件生成密文")
    args = [a for key in keys for a in ("-r", key)]
    return output("age", *args, input=data)


def check_admin():
    regular(ADMIN)
    require(output("age-keygen", "-y", ADMIN).decode().strip() == public_key(KEYS / "admin.pub"),
            "管理员身份未登记，请先检查公钥")


def backup():
    regular(SOURCE)
    require(SOURCE.stat().st_uid == os.getuid() and not SOURCE.stat().st_mode & 0o077,
            "请先确认 sources.yaml 归当前用户所有，权限为 0600")
    keys = recipients()
    check_admin()
    data = SOURCE.read_bytes()
    cipher = encrypted(data, keys)
    require(output("age", "-d", "-i", ADMIN, input=cipher) == data, "回读校验失败")
    put(SUB, cipher)
    print("Mihomo 私有源加密并回读校验通过，请在私库检查并保存变更。")


def restore(identity, replace):
    data = decrypt(SUB, identity)
    require(data.strip(), "密文内容为空，拒绝恢复")
    private_dir(SOURCE.parent)
    if SOURCE.exists():
        regular(SOURCE)
        require(replace or SOURCE.read_bytes() == data,
                "现有订阅与备份不同。确认需要替换后再用 restore --replace")
    put(SOURCE, data)
    print("已恢复 sources.yaml。下一步在 iris-nix 运行 just mihomo-gen。")


def service_files():
    paths = sorted(DESKTOP.glob("*.age"))
    for path in paths:
        regular(path)
        require(NAME.fullmatch(path.stem), "服务文件名只允许小写字母、数字、下划线和连字符")
    return paths


def manage(args):
    keys = recipients()
    check_admin()
    if args.action == "rekey":
        files = service_files()
    else:
        require(NAME.fullmatch(args.name), "请输入不含扩展名的服务名称")
        files = [DESKTOP / (args.name + ".age")]
    # 在隔离目录内执行，避免编辑或批量换钥失败损坏原件。规则仅含公钥。
    with tempfile.TemporaryDirectory(dir=os.getenv("XDG_RUNTIME_DIR")) as tmp:
        work = Path(tmp)
        rules = {p.name: {"publicKeys": keys} for p in files}
        (work / "rules.json").write_text(json.dumps(rules))
        (work / "rules.nix").write_text("builtins.fromJSON (builtins.readFile ./rules.json)")
        for path in files:
            if path.exists():
                regular(path)
                shutil.copyfile(path, work / path.name)
        cmd = ["ragenix", "--rules", "./rules.nix", "-i", str(args.identity)]
        if files:
            if args.action == "rekey":
                cmd += ["-r"]
            else:
                cmd += ["-e", files[0].name]
                if args.action == "replace":
                    require(not sys.stdin.isatty(), "replace 只接收管道或重定向输入")
                    cmd += ["--editor", "-"]
                else:
                    cmd += ["--editor", "nvim -u NONE -i NONE -n"]
            run(*cmd, cwd=work, env={**os.environ, "TMPDIR": tmp})
        changes = {}
        for path in files:
            new = work / path.name
            require(decrypt(new, ADMIN).strip(), "拒绝保存空密钥")
            changes[path] = new.read_bytes()
        if args.action == "rekey" and SUB.exists():
            changes[SUB] = encrypted(decrypt(SUB, args.identity), keys)
        for path, data in changes.items():
            put(path, data)
    print("处理完成，请在私库检查并保存变更。")


def build(target, rev):
    # 仅从已提交的树提取服务密文。私库、订阅、恢复密钥都不作为 Flake 输入。
    host = HOSTS[target]
    git = ["git", "-C", VAULT]
    oid = output(*git, "rev-parse", "--verify", "--end-of-options", rev + "^{commit}").decode().strip()
    entries = output(*git, "ls-tree", "-r", "-z", oid, "--", "desktop", f"recipients/{host}.pub")
    tree = {}
    for entry in entries.split(b"\0"):
        if not entry:
            continue
        meta, path = entry.decode().split("\t", 1)
        mode, kind, blob = meta.split()
        require(mode == "100644" and kind == "blob", "私库只允许普通密文文件和公钥")
        tree[path] = blob
    require(tree.pop(f"recipients/{host}.pub", None), f"该版本未登记 {host} 公钥")
    require(tree, "该版本没有服务密文，普通构建请使用公开 Flake")
    with tempfile.TemporaryDirectory() as tmp:
        (Path(tmp) / "desktop").mkdir()
        for path, blob in tree.items():
            require(re.fullmatch(r"desktop/[a-z0-9][a-z0-9_-]*\.age", path), "不支持的密文路径")
            data = output(*git, "cat-file", "blob", blob)
            # ragenix 默认输出 ASCII 装甲，age 也支持二进制密文。
            run("age-inspect", input=data, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            (Path(tmp) / path).write_bytes(data)
        print(f"服务密文版本 {oid}", file=sys.stderr)
        run("nix", "build", "--no-link", "--print-out-paths", "--no-write-lock-file",
            "--override-input", "mysecrets", "path:" + tmp,
            f".#nixosConfigurations.{target}.config.system.build.toplevel")


def main():
    os.umask(0o077)
    cli = argparse.ArgumentParser(prog="iris-secrets", description="IRIS 服务密钥和订阅管理")
    sub = cli.add_subparsers(dest="action", required=True)
    sub.add_parser("recovery", help="在已挂载的离线介质上生成独立恢复密钥").add_argument(
        "directory", type=Path)
    sub.add_parser("init", help="准备私库，指定离线恢复公钥后创建管理员身份").add_argument(
        "recovery", nargs="?", type=Path)
    add = sub.add_parser("enroll", help="登记桌面主机的 SSH 公钥")
    add.add_argument("host", choices=HOSTS.values())
    add.add_argument("pubkey", type=Path)
    sub.add_parser("backup", help="加密备份 Mihomo 的 sources.yaml")
    for action, help_text in (
        ("edit", "用 ragenix 和 Neovim 编辑服务密钥"),
        ("replace", "从标准输入创建或替换服务密钥"),
        ("rekey", "按当前公钥列表重新加密服务密钥和订阅"),
        ("restore", "解密恢复订阅，默认拒绝覆盖不同内容"),
    ):
        parser = sub.add_parser(action, help=help_text)
        if action in ("edit", "replace"):
            parser.add_argument("name")
        if action == "restore":
            parser.add_argument("--replace", action="store_true")
        parser.add_argument("-i", "--identity", default=ADMIN, type=Path)
    deploy = sub.add_parser("build", help="从私库指定版本构建系统，不激活")
    deploy.add_argument("target", choices=HOSTS.keys())
    deploy.add_argument("rev", nargs="?", default="HEAD")
    args = cli.parse_args()
    if args.action == "recovery":
        recovery_key(args.directory)
        return
    if args.action == "init":
        setup(args.recovery)
        return
    require(VAULT.is_dir() and (VAULT / ".git").is_dir(), "请先初始化或克隆私库")
    for directory in (VAULT, KEYS, DESKTOP, SUB.parent.parent, SUB.parent):
        private_dir(directory)
    if args.action == "enroll":
        pub = public_key(args.pubkey)
        dest = KEYS / (args.host + ".pub")
        require(not dest.exists(), "主机已登记，换钥前请先核对原公钥")
        require(pub not in recipients(), "公钥已登记")
        put(dest, (pub + "\n").encode())
        print("主机公钥已登记。已有密文请运行 rekey。")
    elif args.action == "backup":
        backup()
    elif args.action == "restore":
        restore(args.identity.absolute(), args.replace)
    elif args.action == "build":
        build(args.target, args.rev)
    else:
        args.identity = args.identity.absolute()
        manage(args)


if __name__ == "__main__":
    try:
        main()
    except subprocess.CalledProcessError as exc:
        sys.exit(f"{exc.cmd[0]} 执行失败，退出码 {exc.returncode}")
    except (OSError, UnicodeError) as exc:
        sys.exit(f"无法处理文件，请检查路径和权限 ({type(exc).__name__})")

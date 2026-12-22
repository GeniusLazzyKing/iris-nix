"""完全离线的实际 age/ragenix 往返测试，所有身份和文件均为临时样本。"""
import os
from pathlib import Path
import stat
import subprocess
import sys
import tempfile
import unittest


class VaultTest(unittest.TestCase):
    def command(self, *args, data=b"", ok=True):
        result = subprocess.run(args, cwd=self.home, env=self.env, input=data,
                                capture_output=True, timeout=30)
        self.assertEqual(result.returncode == 0, ok, result.stderr.decode()[-500:])
        return result.stdout

    def cli(self, *args, **kwargs):
        return self.command(sys.executable, "-I", Path(__file__).with_name("manage.py").absolute(),
                            *args, **kwargs)

    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.home = Path(folder.name)
        self.env = dict(os.environ, HOME=folder.name, XDG_RUNTIME_DIR=folder.name,
                        XDG_CONFIG_HOME=str(self.home / ".config"))
        self.vault = self.home / "codes/iris-secrets"
        self.source = self.home / ".config/mihomo/sources.yaml"
        self.cipher = self.vault / "dotfiles/mihomo/sources.yaml.age"
        self.source.parent.mkdir(mode=0o700, parents=True)
        self.source.write_bytes(b"offline: sample\n")
        self.source.chmod(0o600)
        self.command("age-keygen", "-pq=false", "-o", "recovery.key")
        pub = self.command("age-keygen", "-y", "recovery.key")
        (self.home / "recovery.pub").write_bytes(pub)
        self.cli("init", "recovery.pub")

    def test_restore_after_loss(self):
        self.cli("backup")
        self.assertNotIn(self.source.read_bytes(), self.cipher.read_bytes())
        self.source.unlink()
        (self.home / ".ssh/iris-age.key").unlink()
        self.cli("restore", "-i", "recovery.key")
        self.assertEqual(self.source.read_bytes(), b"offline: sample\n")
        self.assertEqual(stat.S_IMODE(self.source.stat().st_mode), 0o600)
        self.assertEqual(stat.S_IMODE(self.source.parent.stat().st_mode), 0o700)

    def test_refuse_overwrite_or_corruption(self):
        self.cli("backup")
        self.source.write_bytes(b"local\n")
        self.cli("restore", ok=False)
        self.command("age-keygen", "-pq=false", "-o", "other.key")
        self.cli("restore", "--replace", "-i", "other.key", ok=False)
        self.cipher.write_bytes(self.cipher.read_bytes()[:-5])
        self.cli("restore", "--replace", ok=False)
        self.assertEqual(self.source.read_bytes(), b"local\n")

    def test_rekey_new_host(self):
        self.cli("replace", "demo", data=b"sample secret")
        self.cli("backup")
        self.command("ssh-keygen", "-q", "-t", "ed25519", "-N", "", "-f", "host")
        file = self.vault / "desktop/demo.age"
        self.command("age", "-d", "-i", "host", file, ok=False)
        self.cli("enroll", "iris-uv", "host.pub")
        self.cli("rekey")
        self.assertEqual(self.command("age", "-d", "-i", "host", file), b"sample secret")
        self.assertEqual(self.command("age", "-d", "-i", "host", self.cipher),
                         self.source.read_bytes())
        self.assertEqual(self.command("age", "-d", "-i", "recovery.key", file), b"sample secret")

    def test_reject_unsafe_input(self):
        self.cli("replace", "../outside", data=b"sample", ok=False)
        self.source.chmod(0o644)
        self.cli("backup", ok=False)
        self.source.unlink()
        self.source.symlink_to(self.home / "recovery.pub")
        self.cli("backup", ok=False)
        self.assertFalse(self.cipher.exists())

    def test_git_allowlist(self):
        self.cli("backup")
        self.cli("replace", "demo", data=b"sample")
        (self.vault / "desktop/plaintext").write_bytes(b"fake")
        (self.vault / "dotfiles/mihomo/sources.yaml").write_bytes(b"fake")
        files = self.command("git", "-C", self.vault, "ls-files", "--others",
                             "--exclude-standard").decode().splitlines()
        self.assertEqual(set(files), {".gitignore", "recipients/admin.pub",
                                     "recipients/recovery.pub", "desktop/demo.age",
                                     "dotfiles/mihomo/sources.yaml.age"})


if __name__ == "__main__":
    unittest.main()

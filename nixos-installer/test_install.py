"""Offline unit tests. Never attach or write to a disk."""
import unittest
from unittest.mock import patch
import install


def sample():
    return [
        dict(model=model, size=size, tran=tran, serial=f"TEST-{i}", type="disk",
             path=f"/dev/fixture{i}", mountpoints=[None], partlabel=None, ro=False, rm=False)
        for i, (model, size, tran) in enumerate(install.EXPECTED.values())
    ]


class GuardTests(unittest.TestCase):
    def test_reordered(self):
        disks = sample()
        self.assertEqual(install.select(disks[::-1])["system"], disks[0])

    def test_missing_and_duplicate(self):
        disks = sample()
        for invalid in ([], disks[:1], disks[1:], disks + [disks[1]]):
            with self.assertRaises(SystemExit):
                install.select(invalid)

    def test_wrong_identity_or_state(self):
        for change in (dict(serial=None), dict(size=123), dict(model="unknown"),
                       dict(tran="usb"), dict(ro=True), dict(rm=True)):
            disks = sample()
            disks[0].update(change)
            with self.assertRaises(SystemExit):
                install.select(disks)

    def test_busy_partition(self):
        for change in (dict(mountpoints=["/"]), dict(mountpoints=["[SWAP]"]),
                       dict(type="crypt"), dict(type="lvm")):
            disks = sample()
            part = dict(disks[1], type="part")
            part.update(change)
            disks[1]["children"] = [part]
            with self.assertRaises(SystemExit):
                install.select(disks)

    def test_unrelated_labels(self):
        disks = sample()
        other = dict(disks[0], model="Other")
        install.select(disks + [other])
        other["partlabel"] = next(iter(install.LABELS))
        with self.assertRaises(SystemExit):
            install.select(disks + [other])

    @patch.object(install, "install")
    @patch.object(install, "check_live")
    @patch.object(install, "probe", return_value={})
    def test_check_is_default(self, probe, check, write):
        with patch("sys.argv", ["iris-install"]):
            install.main()
        check.assert_called_once()
        write.assert_not_called()

    @patch.object(install, "check_live", side_effect=SystemExit("not an ISO"))
    @patch.object(install.subprocess, "run")
    def test_non_live(self, command, check):
        with self.assertRaises(SystemExit):
            install.install({})
        command.assert_not_called()


if __name__ == "__main__":
    unittest.main()

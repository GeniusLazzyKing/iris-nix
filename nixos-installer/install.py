"""Read-only by default. Only the offline iris-uv ISO can start installation."""
import argparse
import getpass
import json
import os
from pathlib import Path
import subprocess
import sys

SYSTEM = "@system@"
FORMAT = "@disko@"
MKPASSWD = "@mkpasswd@"
USER = "@user@"
EXPECTED = {
    "system": ("Samsung SSD 990 PRO 1TB", 1000204886016, "nvme"),
    "data": ("WDC WD4000FYYZ-03UL1B1", 4000787030016, "sata"),
}
LABELS = {"disk-nixos-uv-iris-uv-esp", "disk-nixos-uv-root", "disk-data-uv-data"}
RUN = Path("/run/iris-uv")


def require(condition, reason):
    if not condition:
        raise SystemExit("STOP: " + reason)


def tree(disk):
    yield disk
    for child in disk.get("children", []):
        yield from tree(child)


def select(devices):
    selected = {}
    for role, spec in EXPECTED.items():
        matches = [d for d in devices if d["type"] == "disk" and
                   ((d["model"] or "").strip(), d["size"], d["tran"]) == spec]
        require(len(matches) == 1, f"expected exactly one {role} drive: {spec[0]}")
        disk = matches[0]
        require(disk["serial"] and not disk["rm"], f"unknown or removable {role} drive")
        for node in tree(disk):
            require(node["type"] in ("disk", "part") and not node["ro"] and
                    not any(node["mountpoints"] or []),
                    f"{node['path']} in use, read-only or non-standard")
        selected[role] = disk
    for disk in devices:
        if disk not in selected.values():
            require(not any(node["partlabel"] in LABELS for node in tree(disk)),
                    "other drive has a conflicting partition label")
    return selected


def probe():
    columns = "NAME,PATH,MODEL,SIZE,TRAN,TYPE,SERIAL,RM,RO,MOUNTPOINTS,PARTLABEL"
    raw = subprocess.check_output(["lsblk", "--tree", "-Jb", "-o", columns])
    disks = select(json.loads(raw)["blockdevices"])
    result = {}
    for role, disk in disks.items():
        path = Path(disk["path"])
        require(path.is_block_device(), f"{path} is not a block device")
        prefix = "nvme-" if role == "system" else "ata-"
        ids = sorted(p for p in Path("/dev/disk/by-id").glob(prefix + "*")
                     if p.resolve() == path)
        require(ids, f"no stable ID for {path}")
        result[role] = (ids[0], path, disk["serial"])
    return result


def check_live():
    require(Path("/etc/iris-uv-installer").is_file() and Path("/iso").is_mount(),
            "boot the iris-uv installer ISO first")
    require(Path("/sys/firmware/efi").is_dir(), "UEFI boot required")
    for flag in Path("/sys/firmware/efi/efivars").glob("SecureBoot-*"):
        require(flag.read_bytes()[4:] == b"\0", "unsigned image requires Secure Boot off")
    require(not os.path.lexists(RUN), "installer already active, reboot the ISO")
    mnt = Path("/mnt")
    require(not mnt.is_symlink() and not mnt.is_mount() and
            (not mnt.exists() or not any(mnt.iterdir())), "/mnt must be empty")
    require(Path(SYSTEM, "init").exists() and os.access(FORMAT, os.X_OK),
            "offline installation files missing")


def password_hash():
    first = getpass.getpass(f"New login password for {USER}: ")
    require(first and first == getpass.getpass("Repeat login password: "),
            "empty password or passwords do not match")
    hashed = subprocess.check_output([MKPASSWD, "-m", "yescrypt", "-s"],
                                     input=first + "\n", text=True)
    require(hashed.startswith("$y$"), "cannot generate login password")
    return hashed


def install(targets):
    check_live()
    require(os.geteuid() == 0 and sys.stdin.isatty() and sys.stdout.isatty(),
            "run from the live console as root")
    os.umask(0o022)
    hashed = password_hash()
    print("WARNING: ALL FILES on BOTH drives will be lost, including Windows and /data.")
    phrase = "ERASE iris-uv " + " ".join(d[2][-4:] for d in targets.values())
    require(input(f"Backups verified? Type '{phrase}' to erase both drives: ") == phrase,
            "cancelled before formatting")
    check_live()
    require(probe() == targets, "drive identity changed")
    RUN.mkdir(mode=0o700)
    try:
        for role, (device, _, _) in targets.items():
            (RUN / role).symlink_to(device)
        subprocess.run([FORMAT, "--yes-wipe-all-disks"], check=True, umask=0o022)
        for folder in ("boot", "nix", "persistent", "data", "swap"):
            subprocess.run(["findmnt", "--mountpoint", "/mnt/" + folder, "-n"], check=True)
        directory = Path("/mnt/persistent/etc/iris-uv")
        directory.mkdir(mode=0o700, parents=True)
        os.umask(0o077)
        with (directory / "password-hash").open("x") as stream:
            stream.write(hashed)
        subprocess.run(["nixos-install", "--root", "/mnt", "--system", SYSTEM,
                        "--no-root-password", "--no-channel-copy"], check=True, umask=0o022)
        os.sync()
        print(f"Installed. Reboot without the USB drive and log in as {USER}.")
    finally:
        for role in targets:
            (RUN / role).unlink(missing_ok=True)
        RUN.rmdir()


def main():
    parser = argparse.ArgumentParser(description="iris-uv offline installer (default: check only)")
    parser.add_argument("--install", action="store_true", help="erase BOTH drives after confirmation")
    args = parser.parse_args()
    targets = probe()
    for role, (_, path, serial) in targets.items():
        model, size, _ = EXPECTED[role]
        print(f"{role}: {path} | {model} | {size} bytes | serial ends in {serial[-4:]}")
    check_live()
    if args.install:
        install(targets)
    else:
        print("Read-only checks passed. No data changed.")


if __name__ == "__main__":
    main()

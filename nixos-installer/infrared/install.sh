#!/usr/bin/env bash
# I.R.I.S NIX — 只允许在官方 NixOS ISO 启动的双盘虚拟机内运行
set -euo pipefail
fail() { echo "拒绝写入：$*" >&2; exit 1; }
mode=$1
size=$2
digest=$3
[[ $mode == check || $mode == install || $mode == reuse-data ]] || fail '未知操作'
[[ $size =~ ^[1-9][0-9]{0,10}$ && $digest =~ ^[0-9a-f]{64}$ ]] || fail '镜像参数无效'
[[ $(uname -m) == x86_64 && -d /sys/firmware/efi ]] || fail '请使用 x86_64 UEFI'
[[ $(systemd-detect-virt --vm) =~ ^(kvm|qemu)$ ]] || fail '仅支持 KVM/QEMU 虚拟机'
grep -Eq '^VARIANT_ID="?installer"?$' /etc/os-release || fail '请从官方 Minimal ISO 启动'
[[ $(findmnt -n -M /iso -o FSTYPE) == iso9660 && -f /iso/nix-store.squashfs ]] || fail '未找到安装光盘'
for flag in /sys/firmware/efi/efivars/SecureBoot-*; do
  if [[ -e $flag ]]; then
    [[ $(od -An -tu1 -j4 -N1 "$flag") -eq 0 ]] || fail '请先关闭虚拟机 Secure Boot'
  fi
done

os=/dev/vda
data=/dev/vdb
lsblk -d -o NAME,TYPE,SIZE,RO,MODEL
disks=$(lsblk -dnpo NAME,TYPE | awk '$2 == "disk" {print $1}' | sort)
[[ $disks == "$os"$'\n'"$data" ]] || fail '只允许两块 VirtIO 虚拟盘'
for disk in "$os" "$data"; do
  [[ $(lsblk -npo NAME "$disk") == "$disk" ]] || fail "$disk 存在分区或依赖设备"
  [[ $(lsblk -dno RO,RM,MOUNTPOINTS "$disk" | xargs) == '0 0' ]] || fail "$disk 非空闲可写盘"
  [[ $(blockdev --getss "$disk") == 512 ]] || fail "$disk 逻辑扇区应为 512 字节"
done
capacity=$(blockdev --getsize64 "$os")
(( (capacity == 64 * 1024**3 || capacity == 64000000000) && size < capacity )) || fail '系统盘应为 64 GiB 或 64 GB'
(( $(blockdev --getsize64 "$data") >= 200000000000 )) || fail '数据盘至少 200 GB'
signature=$(wipefs -n --noheadings --output TYPE "$os")
[[ -z $signature ]] || fail '系统盘已有签名，请接入全新空盘'
signature=$(wipefs -n --noheadings --output TYPE "$data")
if [[ -z $signature ]]; then
  echo '数据盘无文件系统签名，可用 --install 进一步检查全盘。'
  [[ $mode != reuse-data ]] || fail '未找到要复用的文件系统'
else
  [[ $(blkid -p -s TYPE -o value "$data") == ext4 &&
     $(blkid -p -s LABEL -o value "$data") == iris-data ]] || fail '数据盘不是原有的 iris-data'
  echo '检测到 ext4 数据盘 iris-data，只能用 --reuse-data 保留。'
  [[ $mode != install ]] || fail '拒绝格式化现有数据盘'
fi
if [[ $mode == check ]]; then exit 0; fi

# 连无分区表、无文件系统签名的裸数据也不能覆盖。
empty_disk() {
  local bytes
  bytes=$(blockdev --getsize64 "$1")
  echo "正在确认 $1 全盘为零，可能需要几分钟。"
  cmp -s -n "$bytes" /dev/zero "$1" || fail "$1 含有数据或读取失败"
}
empty_disk "$os"
if [[ $mode == install ]]; then empty_disk "$data"; fi

echo '正在写入并回读校验系统镜像。'
# 管道读取可能短于 bs，必须拼满块后再按镜像字节数计数。
if ! gzip -dc | dd of="$os" bs=4M iflag=fullblock,count_bytes count="$size" conv=fsync status=none; then
  fail '传输中断或写盘失败，请检查后换用空系统盘'
fi
actual=$(head -c "$size" "$os" | sha256sum)
[[ ${actual%% *} == "$digest" ]] || fail '系统盘校验失败，请更换空系统盘'
if [[ $mode == install ]]; then mkfs.ext4 -q -L iris-data "$data"; fi
sync
echo '安装完成。请在虚拟机内关机，弹出 ISO 后从系统盘启动。'

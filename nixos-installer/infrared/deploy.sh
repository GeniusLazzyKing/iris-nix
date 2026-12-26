#!/usr/bin/env bash
# I.R.I.S NIX — 从 UV 连接虚拟机内的官方安装环境
set -euo pipefail
usage() {
  echo '用法：deploy-infrared [--check | --install | --reuse-data] <虚拟机 IPv4> [SSH 端口]' >&2
  exit 2
}

mode=check
case ${1:-} in
  --check|--install|--reuse-data) mode=${1#--}; shift ;;
esac
(( $# == 1 || $# == 2 )) || usage
host=$1
port=${2:-22}
[[ $host =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || usage
IFS=. read -ra octets <<< "$host"
for n in "${octets[@]}"; do
  [[ $n == 0 || $n != 0* ]] || usage
  (( 10#$n < 256 )) || usage
done
[[ $port =~ ^[1-9][0-9]{0,4}$ ]] || usage
(( port <= 65535 )) || usage

base=$(dirname -- "${BASH_SOURCE[0]}")
payload=${IRIS_PAYLOAD:-$base}
installer=${IRIS_INSTALLER:-$base/install.sh}
size=$(<"$payload/size")
digest=$(<"$payload/sha256")
[[ $size =~ ^[1-9][0-9]+$ && $digest =~ ^[0-9a-f]{64}$ && -s $payload/disk.raw.gz ]]
printf -v script '%q' "$(<"$installer")"

# ISO 重启会生成新主机密钥。单次核对后复用连接，不动个人 known_hosts。
tmp=$(mktemp -d)
client=(ssh -F /dev/null -S "$tmp/master" -p "$port" -o ConnectTimeout=12
  -o ForwardAgent=no -o ClearAllForwardings=yes -o PubkeyAuthentication=no
  -o StrictHostKeyChecking=ask -o "UserKnownHostsFile=$tmp/known_hosts"
  -o GlobalKnownHostsFile=/dev/null -o HostKeyAlgorithms=ssh-ed25519)
target=nixos@$host
cleanup() {
  "${client[@]}" -O exit "$target" 2>/dev/null || true
  rm -rf -- "$tmp"
}
trap cleanup EXIT
echo "在虚拟机控制台核对 ED25519 指纹，只输入 ISO 临时登录密码。目标 $target 端口 $port"
"${client[@]}" -MNf "$target"
remote() {
  "${client[@]}" -o BatchMode=yes -T "$target" "sudo -n bash -c $script -- $1 $size $digest"
}
remote check </dev/null
if [[ $mode == check ]]; then exit 0; fi

if [[ $mode == install ]]; then
  echo '全新安装将写入空系统盘 /dev/vda，格式化空数据盘 /dev/vdb。'
else
  echo '恢复将写入空系统盘 /dev/vda，保留带 iris-data 卷标的 /dev/vdb。'
fi
read -r -p "确认虚拟机及磁盘无误，输入 INSTALL $host 继续：" answer
[[ $answer == "INSTALL $host" ]] || { echo '已取消。' >&2; exit 1; }
remote "$mode" < "$payload/disk.raw.gz"

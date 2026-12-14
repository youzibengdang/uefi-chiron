#!/usr/bin/env bash
# 把本仓库的 overlay/ 叠到一份 Project-Silicium/Mu-Silicium 检出的顶层。
#
#   scripts/apply-overlay.sh /path/to/Mu-Silicium
#
# 只做文件复制，不改动 Mu-Silicium 自己的任何源码；重复执行是幂等的。
# overlay/ 里目前只有：
#   Platforms/Xiaomi/chironPkg/     小米 MIX 2 的平台描述
#   Resources/Configs/chiron.toml   固件基址、BootShim、boot image 参数
# FdtBlob/chiron.dtb 不在这里：它由设备仓库的 firmware preflight（compile-chiron-dtb.py）
# 从 dts/chiron.dts 现场编译后写进这个目录。
set -euo pipefail

UEFI=${1:?usage: apply-overlay.sh /path/to/Mu-Silicium}
HERE=$(cd "$(dirname "$0")/.." && pwd)
SRC=$HERE/overlay

if [ ! -d "$UEFI/Platforms" ]; then
    echo "apply-overlay: $UEFI 看起来不是 Mu-Silicium 检出（没有 Platforms/）" >&2
    exit 1
fi

cd "$SRC"
find . -type f -print0 | while IFS= read -r -d '' f; do
    dst="$UEFI/${f#./}"
    mkdir -p "$(dirname "$dst")"
    cp -f "$f" "$dst"
    echo "  overlay -> ${f#./}"
done

echo "apply-overlay: 完成（目标 $UEFI）"
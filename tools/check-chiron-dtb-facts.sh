#!/usr/bin/env bash
# 从 chiron 原厂 DTB 里核对固件板级常量（只读）。节点名取自 dtc 反编译结果，不猜。
# 用法：bash tools/check-chiron-dtb-facts.sh /path/to/runtime.dtb
set -u
DTB=${1:?usage: check-chiron-dtb-facts.sh runtime.dtb}
ok=0; bad=0
check() { # name expected actual
    if [ "$2" = "$3" ]; then printf '  OK   %-30s %s\n' "$1" "$3"; ok=$((ok+1));
    else printf '  FAIL %-30s 期望 %s，实际 %s\n' "$1" "$2" "$3"; bad=$((bad+1)); fi
}
reg() { fdtget -t x "$DTB" "$1" reg 2>/dev/null | tr -s ' ' | sed 's/^ //;s/ $//'; }
soc() { echo "/soc/$1"; }

echo "== 保留内存（MemoryMapLib / ConfigurationMapLib 的取值依据） =="
check "removed_regions 起点" "0 85800000" "$(reg /reserved-memory/removed_regions@85800000 | cut -d' ' -f1-2)"
check "removed_regions 长度" "0 3700000"  "$(reg /reserved-memory/removed_regions@85800000 | cut -d' ' -f3-4)"
check "splash 起点"          "0 9d400000" "$(reg /reserved-memory/splash_region@9d600000 | cut -d' ' -f1-2)"
check "splash 长度"          "0 2400000"  "$(reg /reserved-memory/splash_region@9d600000 | cut -d' ' -f3-4)"
check "modem 起点"           "0 8d000000" "$(reg /reserved-memory/modem_region@8d000000 | cut -d' ' -f1-2)"
check "modem 长度"           "0 7000000"  "$(reg /reserved-memory/modem_region@8d000000 | cut -d' ' -f3-4)"
check "slpi 止点+长度"       "0 f00000"   "$(reg /reserved-memory/pil_slpi_region@94700000 | cut -d' ' -f3-4)"
check "ipa_gpu 止点"         "0 95600000" "$(reg /reserved-memory/pil_ipa_gpu_region@95600000 | cut -d' ' -f1-2)"

echo "== 寄存器基址（MemoryMapLib 的寄存器区间） =="
check "UFS 控制器 ufshc"     "1da4000 2500"   "$(reg $(soc ufshc@1da4000))"
check "UFS PHY"              "1da7000 da8"    "$(reg $(soc ufsphy@1da7000))"
check "USB3 ssusb"           "a800000 f8c00 c016000 400"  "$(reg $(soc ssusb@a800000))"
check "QUSB2 PHY"            "c012000 2a8 1fcb24c 4"    "$(reg $(soc qusb@c012000))"
check "GCC"                  "100000 b0000"   "$(reg $(soc 'qcom,gcc@100000'))"
check "TLMM pinctrl"         "3400000 c00000" "$(reg $(soc pinctrl@03400000))"
check "IMEM"                 "146bf000 1000"  "$(reg $(soc 'qcom,msm-imem@146bf000'))"

echo "== 内存与 CPU =="
check "memory bank0"         "0 40000000 0 c0000000" "$(reg /memory | cut -d' ' -f1-4)"
n=$(fdtget -l "$DTB" /cpus | grep -c '^cpu@')
check "CPU 节点数"           "8" "$n"

echo
if [ "$bad" -eq 0 ]; then echo "全部 $ok 项通过"; else echo "$bad 项不一致"; exit 1; fi
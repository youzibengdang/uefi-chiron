# uefi-chiron

小米 MIX 2（chiron / MSM8998 v2.1）的 Mu-Silicium 固件平台。

这里**不是**一份 Mu-Silicium 的完整 fork，而是一层 delta（`overlay/`）：Mu-Silicium 本体照旧从
`Project-Silicium/Mu-Silicium` 检出，`scripts/apply-overlay.sh` 把本仓库的 `overlay/` 复制进去，
再交给 UniXNU 的 firmware 驱动编译。

```sh
git clone --depth 1 https://github.com/Project-Silicium/Mu-Silicium.git /path/Mu-Silicium
bash scripts/apply-overlay.sh /path/Mu-Silicium
# 设备仓库里：
./unixnu build firmware -D ../UniXNU-chiron --uefi /path/Mu-Silicium
```

## 为什么是 delta 而不是 fork

Mu-Silicium 连子模块一起有数百 MB，其中 `Binaries/` 每个设备几十 MB。仓库里只放真正属于 chiron 的
平台描述，其余靠检出，体积和同步成本都小得多，也避免把上游源码复制一份出来各自漂移。

## 内容

| 路径 | 作用 |
|---|---|
| `overlay/Platforms/Xiaomi/chironPkg/chiron.dsc` | 平台定义：PCD、库、UniXNU/DarwinBoot 组件 |
| `overlay/Platforms/Xiaomi/chironPkg/chiron.fdf` | 固件卷布局 |
| `overlay/Platforms/Xiaomi/chironPkg/Include/*.inc` | DXE/APRIORI/RAW 驱动清单 |
| `overlay/Platforms/Xiaomi/chironPkg/Library/MemoryMapLib` | chiron 的 UEFI 内存映射 |
| `overlay/Platforms/Xiaomi/chironPkg/Library/ConfigurationMapLib` | chiron 的平台配置表 |
| `overlay/Platforms/Xiaomi/chironPkg/DeviceBuild.py` | 用 stuart 独立构建时的入口（对照调试用） |
| `overlay/Resources/Configs/chiron.toml` | 固件基址/大小、BootShim、boot image 参数 |
| `tools/check-chiron-dtb-facts.sh` | 用原厂 DTB 复核这里填的每一个板级常量 |

## 板级取值与证据

全部对着 MIX 2 原厂 `runtime.dtb` 算过，`tools/check-chiron-dtb-facts.sh` 会重跑 17 项核对：

| 项 | 取值 | 依据 |
|---|---|---|
| 固件卷 | `0x9FC00000` + `0x300000` | splash 区止于 `0x9F800000`，内存止于 `0x100000000`，中间空着；与同 SoC 的 cheeseburger/enchilada/polaris 同值 |
| Kernel 窗口 | `0x80000000` + `0x5800000` | 恰好止于 `removed_regions@85800000` |
| DXE Heap | `0x95700000` + `0x07D00000` | 起点取 chiron 最高的 PIL 保留区（`pil_ipa_gpu` 止于 `0x95700000`），止于 splash 起点 `0x9D400000` |
| Display Reserved | `0x9D400000` + `0x2400000` | `splash_region@9d600000` 的 reg |
| 屏幕 | 1080x2160x32 | MIX 2 是 18:9；用 `SimpleFbDxe` 直接复用启动器留下的 framebuffer |
| UFS | `0x1da0000` + `0x20000` | 覆盖 `ufshc@1da4000`、`ufsphy@1da7000`、`ufsice@1db0000` |
| USB3 | `0x0A800000` + `0x11B000` | `ssusb@a800000`（含 DWC3 `0xa800000+f8c00`） |
| GCC | `0x100000` + `0xB0000` | `qcom,gcc@100000` 实测 |
| TLMM | `0x3400000` + `0xC00000` | `pinctrl@03400000` |
| GIC | D `0x17A00000`+`0x10000`、R `0x17B00000`+`0x100000` | `interrupt-controller@17a00000` 的 reg |
| GIC/timer/APCS | `0x17800000`/`0x17900000` | `timer@17920000` 所在 APCS 块 |

## 已知的板级风险（来自 OnePlus 5 的部分）

驱动本体来自 `Binaries/cheeseburger`（Device-Binaries 里唯一一套 MSM8998 预编译 DXE）。寄存器基址是
SoC 级的，和 MIX 2 的 DTB 对得上；但下面这些是板级的、属于 OnePlus 5：

- `DisplayDxe`（面板初始化序列）——所以 `USE_CUSTOM_DISPLAY_DRIVER = 0`，不用它，改用 `SimpleFbDxe`；
- `ButtonsDxe` 的 GPIO/ADC 映射，MIX 2 的按键位置不同，菜单可能收不到物理键；
- `QcomChargerDxe` / `AdcDxe` 的电池与充电曲线；
- `RawFiles`（`SecParti.cfg`、`tracer_event.cfg`、`QcomChargerCfg.cfg`、`BATTERY.PROVISION`）——
  `Include/RAW.inc` 目前故意留空，不注入错的配置。

USB 通路（`UsbfnDwc3Dxe`、`UsbConfigDxe`、`UsbMsdDxe`、`UsbBusDxe`/`UsbKbDxe`）用的就是
`0xA800000` 的 DWC3，这一块和 MIX 2 的硬件一致，是"USB 能用"的主要指望。

`ConfigurationMapLib` 里 `NumCpus`/`NumActiveCores` 仍是模板值（`0x4`/`0x8`）：这两个键在预编译的
`ChipInfoDxe` 里的确切语义没有源码可查，改了就是猜。等真机日志能读出 ChipInfo 的判断结果再定。

## 校验

```sh
bash tools/check-chiron-dtb-facts.sh /path/to/runtime.dtb   # 17 项板级常量
bash -n scripts/apply-overlay.sh                            # 脚本语法
```

改这里的任何数值，都应该先让上面这条命令通过。
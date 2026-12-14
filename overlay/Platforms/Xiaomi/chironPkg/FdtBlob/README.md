# FdtBlob

`chiron.dtb` 不在这里：它由设备仓库 `UniXNU-chiron` 的 firmware preflight（`scripts/compile-chiron-dtb.py`）
从 `dts/chiron.dts` 加 MSM8998 共享 SoC dtsi 现场编译，写入本目录，再被 `chiron.fdf` 打进固件卷。

同一份 DTB 有两个用途：

- 固件自用：`DtPlatformDxe` 交给运行时，BootShim 校验 base/size；
- `unixnu bootimg` 用 `board.toml [bootimg] dtb` 指向的那一份（来源相同）。
##
#  Xiaomi Mi MIX 2 (chiron), MSM8998 v2.1 — 小米 MIX 2 的 Mu-Silicium 平台描述。
#
#  这份 DSC 以 Platforms/OnePlus/cheeseburgerPkg/cheeseburger.dsc 为模板（同为 MSM8998），
#  板级差异只改有真机证据的项：
#    - 屏幕：1080x2160（MIX 2 是 18:9），启动 logo 缓冲 0x9d400000 + 0x2400000（原厂 DTB 的
#      splash_region@9d600000 写成 0x9d400000 起始，与 cheeseburger 同值）
#    - SMBIOS：Xiaomi / Mi MIX 2 / chiron
#    - 内存映射与 ConfigurationMap 见 Library/ 下两个 Lib 的注释
#
#  仅支持 AARCH64；CLANGPDB 工具链由 UniXNU 的 firmware 驱动传入。
##

[Defines]
  PLATFORM_NAME                  = chiron
  PLATFORM_GUID                  = 7B3C1D42-5E8A-4F19-9C6D-2A5B8E4F1C73
  PLATFORM_VERSION               = 0.1
  DSC_SPECIFICATION              = 0x00010005
  OUTPUT_DIRECTORY               = Build/chironPkg
  SUPPORTED_ARCHITECTURES        = AARCH64
  BUILD_TARGETS                  = RELEASE|DEBUG
  SKUID_IDENTIFIER               = DEFAULT
  FLASH_DEFINITION               = chironPkg/chiron.fdf
  # 0 = 用 SiliciumPkg 的 SimpleFbDxe 直接复用启动器留下的 framebuffer；
  # 1 = 用 Binaries 里的 DisplayDxe（那套面板初始化序列是 OnePlus 5 的，MIX 2 上不能用）。
  USE_CUSTOM_DISPLAY_DRIVER      = 0

!include NazgulPkg/NazgulPkg.dsc.inc

[PcdsFixedAtBuild]
  #
  # DDR：系统内存基址与原厂 DTB 的 kernel 窗口对齐（0x80000000..0x85800000，
  # 紧邻 removed_regions@85800000）。0x40000000..0x80000000 不进 UEFI 映射。
  #
  gArmTokenSpaceGuid.PcdSystemMemoryBase|0x80000000

  #
  # UEFI Stack：0x9FF90000 + 0x40000，落在 0x9F800000..0x100000000 这段空闲区尾部，
  # 与原厂 DTB 的 splash_region（0x9d400000 + 0x2400000，止于 0x9F800000）不重叠。
  #
  gArmPlatformTokenSpaceGuid.PcdCPUCoresStackBase|0x9FF90000
  gArmPlatformTokenSpaceGuid.PcdCPUCorePrimaryStackSize|0x40000

  #
  # SMBIOS
  #
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemManufacturer|"Xiaomi"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemModel|"Mi MIX 2"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailModel|"chiron"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailSku|"chiron"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemBoardModel|"Mi MIX 2"

  #
  # Simple Frame Buffer：MIX 2 是 1080x2160
  #
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferWidth|1080
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferHeight|2160
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferColorDepth|32

  #
  # Platform PEI
  #
  gQcomPkgTokenSpaceGuid.PcdPlatformType|"LA"

[LibraryClasses]
  #
  # Memory Libraries
  #
  MemoryMapLib|chironPkg/Library/MemoryMapLib/MemoryMapLib.inf

  #
  # QCOM Libraries
  #
  ConfigurationMapLib|chironPkg/Library/ConfigurationMapLib/ConfigurationMapLib.inf

  #
  # UniXNU 需要的库（见 UniXNU docs/porting/uefi-firmware.md「Required integration」）
  #
  # UniXNULib 是 UniXNU.efi 与 UniXNUDxe 的实现主体（菜单、配置、切片、注入），
  # 三个 INF 都 <LibraryClasses> 里点名要它；固件自带实现，不链外部 .efi。
  UniXNULib|UniXNUPkg/Library/UniXNULib/UniXNULib.inf
  HobLib|MdePkg/Library/DxeHobLib/DxeHobLib.inf
  FdtLib|MdePkg/Library/BaseFdtLib/BaseFdtLib.inf

[Components]
  #
  # UniXNU：启动菜单 + 配置读取 + 固件启动项注册 + initrd 块设备
  #
  UniXNUPkg/Application/UniXNU/UniXNU.inf
  UniXNUPkg/Driver/UniXNUDxe/UniXNUDxe.inf
  UniXNUPkg/Driver/UniXNURamDiskDxe/UniXNURamDiskDxe.inf

  #
  # DarwinBoot：XNU 加载器
  #
  DarwinBootPkg/Driver/DarwinBoot.inf
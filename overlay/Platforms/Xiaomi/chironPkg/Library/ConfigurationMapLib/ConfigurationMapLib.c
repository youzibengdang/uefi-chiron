#include <Library/ConfigurationMapLib.h>

/*
 * Xiaomi Mi MIX 2 (chiron) / MSM8998 v2.1 的平台配置表。
 *
 * 这些值是 8998 平台级的，来自同 SoC 的 cheeseburgerPkg 模板；能在 MIX 2 原厂 DTB 上核对
 * 的已经核对过（tools/check-chiron-dtb-facts.sh）：
 *   SharedIMEMBaseAddr  0x146bf000  = DTB 的 qcom,msm-imem@146bf000
 *   DBIDumpDDRBase      0x9ffd0000  = MemoryMapLib 的 "DBI Dump"
 *   TzAppsRegnAddr/Size 0x86d00000 + 0x2200000 = 止于 0x88F00000，正好是 chiron
 *                       removed_regions@85800000 的末尾
 *   PSHoldOffset        0xc000      = PMIC PSHOLD 在 SPMI 上的偏移（platform 级）
 *
 * 未在 MIX 2 上核对、仍沿用模板的两项：NumCpus(0x4) / NumActiveCores(0x8)。chiron 的 DTB
 * 有 8 个 cpu 节点，但这两个键在预编译的 ChipInfoDxe 里的确切语义（簇数 vs 核数）没有源码
 * 可查，改它等于猜，所以先不动，等真机日志能读出 ChipInfo 的判断结果再说。
 */

STATIC
EFI_CONFIGURATION_ENTRY_DESCRIPTOR
gConfigurationDescriptor[] = {
  // Configuration Map
  {"NumCpusFuseAddr", 0x5c04c},
  {"EnableShell", 0x1},
  {"SharedIMEMBaseAddr", 0x146bf000},
  {"DloadCookieAddr", 0x1fd3000},
  {"DloadCookieValue", 0x10},
  {"MemoryCaptureModeOffset", 0x1c},
  {"AbnormalResetOccurredOffset", 0x24},
  {"DBIDumpDDRBase", 0x9ffd0000},
  {"NumCpus", 0x4},
  {"NumActiveCores", 0x8},
  {"MaxLogFileSize", 0x400000},
  {"USBHS1_Config", 0x0},
  {"UsbFnIoRevNum", 0x10001},
  {"PwrBtnShutdownFlag", 0x0},
  {"Sdc1GpioConfigOn", 0x1e92},
  {"Sdc2GpioConfigOn", 0x1e92},
  {"Sdc1GpioConfigOff", 0xa00},
  {"Sdc2GpioConfigOff", 0xa00},
  {"EnableSDHCSwitch", 0x1},
  {"PSHoldOffset", 0xc000},
  {"PSHoldSHFT", 0x0},
  {"GCCResetValueAddress", 0x146bf028},
  {"SecurityFlag", 0xc4},
  {"TzAppsRegnAddr", 0x86d00000},
  {"TzAppsRegnSize", 0x2200000},
  {"EnableLogFsSyncInRetail", 0x0},
  {"EnableSecurityHoleForSplashPartition", 0x0}
};

VOID
GetConfigurationMap (
  OUT EFI_CONFIGURATION_ENTRY_DESCRIPTOR **ConfigurationDescriptor,
  OUT UINT8                               *ConfigurationDescriptorCount)
{
  // Pass Data
  *ConfigurationDescriptor      = gConfigurationDescriptor;
  *ConfigurationDescriptorCount = ARRAY_SIZE (gConfigurationDescriptor);
}
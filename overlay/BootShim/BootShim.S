/*
 * 上游 Project-Silicium/Mu-Silicium @08427148 的 BootShim/BootShim.S，只改了一行：
 *
 *   -  .quad FD_SIZE         /* Image Size */
 *   +  .quad (_Payload - _Head) + FD_SIZE  /* Image Size: BootShim + firmware volume */
 *
 * 为什么必须改：arm64 Image 头的 image_size 字段按规范是“整个内核镜像的大小”，
 * 而 BootShim 是把固件卷搬到 FD_BASE 的搬运层，镜像实体是 BootShim + 固件卷。
 * 上游写的 FD_SIZE 只算了固件卷、漏了 112 字节的搬运代码，导致
 * unixnu bootimg 的头部校验直接报
 *   the ARM64 image header does not describe the shim plus the firmware volume
 * （校验条件是 shim[56:60] == "ARM\x64" 且 (text_offset, image_size) == (FD_BASE, len(shim)+FD_SIZE)）。
 *
 * 头的布局不动：8 字节两条指令 + text_offset/image_size/flags/res2/res3/res4 六个 quad
 * = 64 字节，magic "ARM\x64" 正好落在 0x38，res5 在 0x3c，这是 arm64 Image 的强制位置。
 * 实测（clang-18, -DFD_BASE=0x9FC00000 -DFD_SIZE=0x300000）：shim 112 字节，
 * magic 在 0x38，image_size = 0x300070，_Payload 偏移等于文件长度。
 *
 * 这份文件由 uefi-chiron 的 overlay 机制直接覆盖到 Mu-Silicium 同名路径，
 * 不改上游仓库、不需要打 patch。上游升 pin 时要重新比对。
 */

_Head:
  adr   x1, _Payload    /* Set _Entry address */
  b     _Start          /* Jump to the real code */

#if REQUIRES_KERNEL_HEADER == 1
_StackBase:
  .quad FD_BASE         /* Text Offset */

_StackSize:
  .quad (_Payload - _Head) + FD_SIZE  /* Image Size: BootShim + firmware volume */
  .quad 0               /* Flags */
  .quad 0               /* Reserved */
  .quad 0               /* Reserved */
  .quad 0               /* Reserved */
  .ascii "ARM\x64"      /* ARM64 Magic */
  .long 0               /* Reserved */
#endif

_Start:
  mov   x4, x1
  ldr   x5, =FD_BASE
  cmp   x4, x5
  beq   _Entry
  ldr   x6,  =FD_SIZE

_CopyLoop:
  ldp   x2, x3, [x4], #16
  stp   x2, x3, [x5], #16
  subs  x6, x6, #16
  b.ne  _CopyLoop
  ldr   x5, =FD_BASE

_Entry:
  br    x5

_Dead:
  b     _Dead

.text
.align 4

_Payload:

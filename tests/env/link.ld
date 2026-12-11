/* PentaRV test link script: 256 KiB RAM at 0x0, tohost at a fixed address */
OUTPUT_ARCH( "riscv" )
ENTRY(_start)

SECTIONS
{
  . = 0x00000000;
  .text.init : { *(.text.init) }
  . = ALIGN(0x100);
  .text : { *(.text) }
  . = ALIGN(0x100);
  .data : { *(.data) *(.sdata) *(.rodata*) }
  .bss : { *(.bss) *(.sbss) }
  _end = .;
  .tohost 0x0003F000 : { *(.tohost) }
}

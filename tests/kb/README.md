# Keyboard adapter test

`kbtest.c` reads the pads as the kernel's `ReadButtons()` does, then a key
as the kernel's keyboard code does, and sends each key byte it gets on
USART0 (`K` + byte; `S` at the start, `E` at the end).

To run it in the system simulation, build it as the boot program (so the
simulation doesn't have to go through Bootloader5) and build `Vsim_system`
with the generated `bootloader_init.vh` first on the include path:

    avr-gcc -mmcu=atmega644 -Os -Wl,--section-start=.text=0xF000 -o kbboot.elf kbtest.c
    avr-objcopy -O ihex kbboot.elf kbboot.hex
    mkdir -p inc && ../../tools/hex2mem.py --gowin-init kbboot.hex inc/bootloader_init.vh
    # in a copy of sim/, add -I<this folder>/inc before -I../rtl in the
    # 'system' rule, then: make system
    UART_BIT=16 sysobj/Vsim_system kbboot.hex -n -t 4

Expected: `S`, then `K` with 1C F0 1C 32 F0 32 (the key bytes queued in
`sim/kb_adapter_model.v`), then `E`.

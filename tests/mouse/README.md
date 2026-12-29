# SNES mouse test

`mousetest.c` reads pad 1 as the kernel does with `SNES_MOUSE` and the
mouse enabled (`ReadButtons()` with its slow timing, then
`ReadMouseExtendedData()`), every ~4 ms, and sends the 32 bits on USART0
whenever they change (`M`, then the button word and the movement word,
high bytes first). At the end it steps the mouse's sensitivity once, as
`SetMouseSensitivity()` does, and reads again (`X`, then the same).

Run it as the boot program, as described in `tests/kb/README.md`:

    avr-gcc -mmcu=atmega644 -Os -Wl,--section-start=.text=0xF000 -o mboot.elf mousetest.c
    avr-objcopy -O ihex mboot.elf mboot.hex
    ../../tools/hex2mem.py --gowin-init mboot.hex inc/bootloader_init.vh
    UART_BIT=16 sysobj/Vsim_system mboot.hex -n -t 22 \
        -m 2:0004:0:3 -m 5:8200:200:2 -m 8:0083:0:2

Expected: the first read comes from the emulated pad (`0000`); once the
scanner has found the mouse (a few ms), port 1 is in direct mode and the
words are `8000 0000` with the movement of each frame read once: `0004`
(right 4), `8200` with buttons `8200` (up 2, left button), `0083` (left
3). After the sensitivity step the button word is `8400` (sensitivity 1).

# ATmega644 details

`hwdetail.S` exercises the details added from later CUzeBox-ex fixes (see
the Verification section of the main README) and stores what it sees from
0x0100 in SRAM, so the lock-step test compares it:

- signature row and calibration bytes (SIGRD) and fuses / lock bits
  (BLBSET) read with LPM, with 0-4 cycles between the SPMCSR write and LPM,
  and after SPMEN is cleared;
- programming lock bits with SPM in BLBSET mode, then reading them back;
- back-to-back SPDR writes at fosc/2, 15-18 cycles apart (WCOL / SPIF);
- the TXC0 time of a byte written right after UBRR0L (7N1, UBRR0 = 8);
- SBI / CBI on TIFR1 with a flag set.

    avr-gcc -mmcu=atmega644 -nostartfiles -nostdlib -x assembler-with-cpp hwdetail.S -o hwdetail.elf
    avr-objcopy -O ihex hwdetail.elf hwdetail.hex
    ../../sim/lsobj/Vls_top hwdetail.hex -n 20000 -m 1

Expected SRAM from 0x0100 (with the game's reset vector, not the
bootloader's): `1E 9A 96 9A 09 9A`, `D7 FF FF D3 00 00` (the last two from
flash), `1E 1E 1E 1E 3F 3F`, `FC 08`, `41 C1 C1 81`, `23 05`, `01 01 01`.

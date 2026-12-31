; Fuse / lock / signature reads with SPM + LPM at different delays, a lock
; bit program, and an SPI collision check; results stored to SRAM 0x0100+.
#define SPMCSR 0x37
#define SPCR 0x2C
#define SPSR 0x2D
#define SPDR 0x2E
.org 0
  rjmp start
.org 0x80
start:
  ldi r26, 0x00
  ldi r27, 0x01          ; X = 0x0100
  ; --- signature / calibration, Z = 0..5, LPM right after the write
  ldi r20, 0
1:mov r30, r20
  clr r31
  ldi r16, 0x21
  out SPMCSR, r16
  lpm r0, Z
  st X+, r0
  inc r20
  cpi r20, 6
  brne 1b
  ; --- fuses / lock, Z = 0..5
  ldi r20, 0
2:mov r30, r20
  clr r31
  ldi r16, 0x09
  out SPMCSR, r16
  lpm r0, Z
  st X+, r0
  inc r20
  cpi r20, 6
  brne 2b
  ; --- delays 0..5 nops between the write and LPM (Z = 0, SIGRD)
  clr r30
  clr r31
  ldi r16, 0x21
  out SPMCSR, r16
  lpm r0, Z
  st X+, r0
  out SPMCSR, r16
  nop
  lpm r0, Z
  st X+, r0
  out SPMCSR, r16
  nop
  nop
  lpm r0, Z
  st X+, r0
  out SPMCSR, r16
  nop
  nop
  nop
  lpm r0, Z
  st X+, r0
  out SPMCSR, r16
  nop
  nop
  nop
  nop
  lpm r0, Z
  st X+, r0
  ; window closed by clearing SPMEN
  out SPMCSR, r16
  clr r17
  out SPMCSR, r17
  lpm r0, Z
  st X+, r0
  ; --- lock bits: program 0xFC (LB1, LB2) with SPM BLBSET, read back
  ldi r16, 0xFC
  mov r0, r16
  ldi r16, 0x09
  out SPMCSR, r16
  spm
  ldi r30, 1
  out SPMCSR, r16
  lpm r0, Z
  st X+, r0
  in r0, SPMCSR
  st X+, r0
  ; --- SPI: back-to-back writes at gaps 14..19 cycles, record WCOL / SPIF
  ldi r16, 0x50          ; SPE, MSTR, fosc/4
  out SPCR, r16
  ldi r16, 0x01          ; SPI2X -> fosc/2
  out SPSR, r16
  ldi r18, 0x55
  out SPDR, r18
  rcall wait12
  nop
  nop
  out SPDR, r18          ; 15 cycles after
  in r0, SPSR
  st X+, r0
  in r0, SPDR
  rcall wait12
  rcall wait12
  out SPDR, r18
  rcall wait12
  nop
  nop
  nop
  out SPDR, r18          ; 16 cycles after
  in r0, SPSR
  st X+, r0
  in r0, SPDR
  rcall wait12
  rcall wait12
  out SPDR, r18
  rcall wait12
  nop
  nop
  nop
  nop
  out SPDR, r18          ; 17
  in r0, SPSR
  st X+, r0
  in r0, SPDR
  rcall wait12
  rcall wait12
  out SPDR, r18
  rcall wait12
  nop
  nop
  nop
  nop
  nop
  out SPDR, r18          ; 18
  in r0, SPSR
  st X+, r0
  in r0, SPDR
  ; --- USART: sts UBRR0L=8; sts UDR0 (7N1), time TXC0 with Timer1
  ldi r16, 0x01
  sts 0x81, r16          ; TCCR1B: clk/1
  ldi r16, 0x04
  sts 0xC2, r16          ; UCSR0C: 7N1
  ldi r16, 0x08
  sts 0xC1, r16          ; TXEN0
  ldi r16, 8
  sts 0xC4, r16          ; UBRR0L = 8
  clr r16
  sts 0x85, r16
  sts 0x84, r16          ; TCNT1 = 0
  ldi r16, 0x40
  sts 0xC0, r16          ; clear TXC0
  sts 0xC6, r16          ; UDR0
3:lds r16, 0xC0
  sbrs r16, 6
  rjmp 3b
  lds r0, 0x84
  st X+, r0
  lds r0, 0x85
  st X+, r0
  ; --- SBI / CBI on TIFR1 with all three flags set
  ldi r16, 0x07
  out 0x16, r16          ; clear
  clr r16
  sts 0x81, r16          ; stop timer
  ldi r16, 0xFF
  sts 0x85, r16
  ldi r16, 0xF0
  sts 0x84, r16
  ldi r16, 0xF8
  sts 0x89, r16
  sts 0x88, r16          ; OCR1A
  sts 0x8B, r16
  sts 0x8A, r16          ; OCR1B
  ldi r16, 0x01
  sts 0x81, r16
  rcall wait12
  rcall wait12
  clr r16
  sts 0x81, r16
  in r0, 0x16
  st X+, r0
  cbi 0x16, 0
  in r0, 0x16
  st X+, r0
  sbi 0x16, 1
  in r0, 0x16
  st X+, r0
done:
  rjmp done
wait12:                 ; rcall 3 + 5 nops + ret 4 = 12
  nop
  nop
  nop
  nop
  nop
  ret

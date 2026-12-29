// SNES mouse test: reads port 1 as the kernel does with SNES_MOUSE and the
// mouse enabled (ReadButtons + ReadMouseExtendedData), every ~4 ms, and
// sends 'M' lo-hi lo-lo hi-hi hi-lo on USART0 when the word changes. Then
// steps the sensitivity once, as SetMouseSensitivity() does, and reads again.
#define F_CPU 28636360UL
#include <avr/io.h>
#include <util/delay.h>
#define Wait200ns() asm volatile("lpm\n\tlpm\n\t" ::: "r0")
#define Wait100ns() asm volatile("lpm\n\t" ::: "r0")
#define LATCH PA2
#define CLOCK PA3
static void tx(unsigned char c){ while(!(UCSR0A&(1<<UDRE0))); UDR0=c; }
static unsigned int lo, hi;
static void ReadButtons(void){
    unsigned char i; lo=0;
    PORTA|=_BV(LATCH); _delay_us(1); PORTA&=~_BV(LATCH);
    for(i=0;i<16;i++){
        lo>>=1; _delay_us(5);
        PORTA&=~_BV(CLOCK);
        if((PINA&1)==0) lo|=0x8000;
        PORTA|=_BV(CLOCK); _delay_us(5);
    }
}
static void ReadExt(void){
    unsigned char i; hi=0;
    if(!(lo&0x8000)) return;
    for(i=0;i<16;i++){
        hi<<=1;
        PORTA&=~_BV(CLOCK); Wait200ns(); Wait200ns();
        if((PINA&1)==0) hi|=1;
        PORTA|=_BV(CLOCK); _delay_us(5);
    }
}
static void report(void){ tx('M'); tx(lo>>8); tx(lo); tx(hi>>8); tx(hi); }
int main(void){
    unsigned int n, plo=0xFFFF, phi=0xFFFF;
    DDRA|=_BV(LATCH)|_BV(CLOCK); PORTA|=_BV(CLOCK);
    UBRR0=0; UCSR0B=(1<<TXEN0); UCSR0C=3<<UCSZ00;
    tx('S');
    for(n=0;n<70;n++){
        ReadButtons(); ReadExt();
        if(lo!=plo || hi!=phi){ report(); plo=lo; phi=hi; }
        _delay_ms(4);
    }
    // one sensitivity step, as SetMouseSensitivity()
    PORTA|=_BV(LATCH); PORTA&=~_BV(CLOCK);
    Wait200ns(); Wait200ns(); Wait200ns(); Wait100ns();
    PORTA|=_BV(CLOCK); PORTA&=~_BV(LATCH);
    _delay_us(3);
    ReadButtons(); ReadExt(); tx('X'); report();
    tx('E');
    for(;;);
}

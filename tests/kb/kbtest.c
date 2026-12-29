// Keyboard adapter test: reads the pads like the Uzebox kernel's
// ReadButtons(), then a key like its _ReadKey(KB_SEND_END), and sends every
// non-zero key byte on USART0. 'P' + byte for P2's pad word low byte once.
#include <avr/io.h>
#define Wait200ns() asm volatile("lpm\n\tlpm\n\t" ::: "r0")
#define Wait100ns() asm volatile("lpm\n\t" ::: "r0")
#define LATCH PA2
#define CLOCK PA3
static void tx(unsigned char c){ while(!(UCSR0A&(1<<UDRE0))); UDR0=c; }
static unsigned int p1,p2;
static void ReadButtons(void){
    unsigned char i; p1=p2=0;
    PORTA|=_BV(LATCH); Wait200ns(); Wait200ns(); PORTA&=~_BV(LATCH);
    for(i=0;i<16;i++){
        p1>>=1; p2>>=1;
        PORTA&=~_BV(CLOCK); Wait200ns(); Wait200ns(); Wait200ns(); Wait200ns(); Wait200ns();
        if((PINA&1)==0) p1|=0x8000;
        if((PINA&2)==0) p2|=0x8000;
        PORTA|=_BV(CLOCK); Wait200ns(); Wait200ns(); Wait200ns(); Wait200ns(); Wait200ns();
    }
}
static unsigned char ReadKey(unsigned char command){
    unsigned char data=0,i;
    PORTA&=~_BV(CLOCK); PORTA|=_BV(LATCH);
    Wait200ns(); Wait200ns(); Wait200ns(); Wait200ns(); Wait200ns();
    PORTA&=~_BV(LATCH); PORTA|=_BV(CLOCK);
    Wait200ns(); Wait200ns(); Wait200ns(); Wait200ns(); Wait200ns();
    for(i=0;i<8;i++){
        data<<=1;
        if(command&0x80) PORTA|=_BV(LATCH); else PORTA&=~_BV(LATCH);
        PORTA&=~_BV(CLOCK);
        command<<=1;
        Wait100ns();
        if((PINA&(1<<PA1))!=0) data|=1;
        PORTA|=_BV(CLOCK);
    }
    PORTA&=~_BV(LATCH);
    return data;
}
static void delay(unsigned int n){ while(n--) asm volatile("nop"); }
int main(void){
    unsigned int n;
    DDRA|=_BV(LATCH)|_BV(CLOCK); PORTA|=_BV(CLOCK);
    UBRR0=0; UCSR0B=(1<<TXEN0); UCSR0C=3<<UCSZ00;
    tx('S');
    for(n=0;n<12;n++){
        ReadButtons();
        unsigned char k=ReadKey(0x01);
        if(k){ tx('K'); tx(k); }
        delay(4000);
    }
    tx('E');
    for(;;);
}

// Behavioural model of the Uzebox keyboard adapter (ATtiny85 firmware v2,
// demos/KeyboardFirmware in the Uzebox repo) for the system simulation.
// Host protocol: start = clock low while latch high, then latch low and
// clock high; then 8-bit transfers in USI three-wire slave mode: the host's
// latch line is DI (sampled on the clock's falling edge), the data line is
// DO (changes on the rising edge). Command 0x00 = send the next key byte,
// 0x01 = end (the adapter turns the USI off). Inputs are sampled through a
// 2-flop synchroniser and the output is delayed, like a 16 MHz ATtiny.
module kb_adapter_model #(
    parameter N = 6,
    parameter [8*N-1:0] KEYS = {8'h1C, 8'hF0, 8'h1C, 8'h32, 8'hF0, 8'h32}
)(
    input  wire clk,
    input  wire latch,
    input  wire sclk,
    output reg  data
);
    reg [1:0] ls, cs;
    reg       c_q;
    reg [1:0] host;         // 0 idle, 1 start seen, 2 USI on
    reg [7:0] usidr;
    reg [3:0] nbit;
    integer   head = 0;
    reg [7:0] do_q [0:2];   // output delay line
    initial begin
        ls = 0; cs = 2'b11; c_q = 1; host = 0; usidr = 0; nbit = 0; data = 1;
        do_q[0] = 1; do_q[1] = 1; do_q[2] = 1;
    end
    function [7:0] next_key; input dummy; begin
        if (head < N) begin next_key = KEYS[8*(N-1-head) +: 8]; head = head + 1; end
        else next_key = 8'h00;
    end endfunction
    reg dout;
    always @(posedge clk) begin
        ls <= {ls[0], latch}; cs <= {cs[0], sclk}; c_q <= cs[1];
        case (host)
        2'd0: if (!cs[1] && ls[1]) host <= 2'd1;
        2'd1: if (cs[1] && !ls[1]) begin
                  host <= 2'd2; usidr <= next_key(0); nbit <= 0;
              end
        2'd2: begin
            if (c_q && !cs[1]) begin                  // falling edge: shift DI in
                usidr <= {usidr[6:0], ls[1]};
                nbit  <= nbit + 1;
            end else if (!c_q && cs[1] && nbit == 8) begin   // 8th rising edge: overflow
                nbit <= 0;
                if (usidr == 8'h00)      usidr <= next_key(0);
                else if (usidr == 8'h01) begin usidr <= 8'h00; host <= 2'd0; end
                else                     usidr <= 8'h00;
            end
        end
        endcase
        // DO follows USIDR's MSB, updated on rising edges (and on load)
        if (host == 2'd2 && (!c_q && cs[1] || nbit == 0)) dout = usidr[7];
        else if (host != 2'd2) dout = 1'b1;
        do_q[0] <= dout; do_q[1] <= do_q[0]; do_q[2] <= do_q[1];
        data <= do_q[2];
    end
endmodule

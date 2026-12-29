// Behavioural model of a SNES mouse for the system simulation.
// 32 bits per read, low = 1: bits 1-16 as the kernel stores them (bit 10 =
// left button, bit 9 = right, bits 11-12 sensitivity, bits 13-16 = 0001),
// then the Y byte and the X byte (direction bit, then 7-bit speed). The
// movement is counted between reads and cleared when the latch rises, so
// any read that isn't the game's own uses movement up. A clock pulse while
// the latch is high steps the sensitivity (0, 1, 2).
module snes_mouse_model (
    input  wire        clk,
    input  wire        latch,
    input  wire        sclk,
    input  wire        stb,       // add dx / dy to the movement count
    input  wire signed [7:0] dx,  // + = right
    input  wire signed [7:0] dy,  // + = down
    input  wire [15:0] btn,       // kernel bit order, 1 = pressed (0x200 left)
    output wire        data
);
    reg [31:0] sr = 32'hFFFFFFFF;
    reg        l_q = 0, c_q = 1;
    reg [1:0]  sens = 0;
    integer    ax = 0, ay = 0;
    function [7:0] axis; input integer v; integer m; begin
        m = v < 0 ? -v : v; if (m > 127) m = 127;
        axis = {v < 0, m[6:0]};
    end endfunction
    reg [15:0] lo, hi;
    always @(posedge clk) begin
        l_q <= latch; c_q <= sclk;
        if (latch && !l_q) begin
            lo = (btn & 16'h03FF) | {4'b1000, sens, 10'd0};
            hi = {axis(ay), axis(ax)};
            sr <= {~{hi[0], hi[1], hi[2], hi[3], hi[4], hi[5], hi[6], hi[7],
                     hi[8], hi[9], hi[10], hi[11], hi[12], hi[13], hi[14], hi[15]}, ~lo};
            ax = 0; ay = 0;
        end else if (latch && sclk && !c_q)
            sens <= (sens == 2'd2) ? 2'd0 : sens + 2'd1;
        else if (!latch && sclk && !c_q)
            sr <= {1'b0, sr[31:1]};
        if (stb) begin ax = ax + dx; ay = ay + dy; end
    end
    assign data = sr[0];
endmodule

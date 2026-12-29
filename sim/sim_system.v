// Top level for the full UzeTang system simulation (Verilator)
module sim_system (
    input  wire        clk,
    input  wire        clk_pix,
    input  wire        rst,
    input  wire        rst_pix,
    input  wire        lock_en,
    input  wire        ld_we,
    input  wire [14:0] ld_addr,
    input  wire [15:0] ld_data,
    input  wire [15:0] pad1_buttons,
    input  wire        pad1_connected,
    // SNES mouse on port 1 instead of the scripted pad (scanned like the board)
    input  wire        mouse_on,
    input  wire        mouse_p2,      // 1: the mouse is on port 2 (no keyboard)
    input  wire        mouse_stb,
    input  wire [7:0]  mouse_dx,
    input  wire [7:0]  mouse_dy,
    input  wire [15:0] mouse_btn,
    output wire        sd_sck,
    output wire        sd_mosi,
    output wire        sd_cs_n,
    input  wire        sd_miso,
    output wire        uart_tx,
    input  wire        uart_rx,
    output wire        esp_rst_n,
    output wire        led_sd,
    output wire        led_ram,
    output wire        video_locked,
    output wire        waiting,
    output wire        dbg_istart,
    output wire [15:0] dbg_pc,
    output wire        cpu_ce,
    output wire [31:0] sdram_errors
);
    wire        cke, cs_n, ras_n, cas_n, we_n, dq_oe;
    wire [10:0] a;
    wire [1:0]  ba;
    wire [3:0]  dqm;
    wire [31:0] dq_o, dq_i;

    // Uzebox keyboard adapter on P2 (sees idle pad lines until direct mode)
    wire        kb_data, p1_direct, p2_direct, avr_latch, avr_clock;
    kb_adapter_model kb (
        .clk(clk), .latch(p2_direct ? avr_latch : 1'b0),
        .sclk(p2_direct ? avr_clock : 1'b1), .data(kb_data)
    );

    // SNES mouse on P1 (or P2), read by the board's scanner until direct mode
    wire [15:0] s1_btn;
    wire        s1_conn, s1_mouse, s1_latch, s1_clk, m_data;
    wire        m_direct = mouse_p2 ? p2_direct : p1_direct;
    snes_pad_scan #(.FREQ(28_687_500)) scan1 (
        .clk(clk), .rst(rst | m_direct | !mouse_on), .pad_latch(s1_latch), .pad_clk(s1_clk),
        .pad_data(m_data), .buttons(s1_btn), .connected(s1_conn), .mouse(s1_mouse)
    );
    snes_mouse_model mouse (
        .clk(clk), .latch(m_direct ? avr_latch : s1_latch),
        .sclk(m_direct ? avr_clock : s1_clk), .stb(mouse_stb),
        .dx(mouse_dx), .dy(mouse_dy), .btn(mouse_btn), .data(m_data)
    );
    wire m1 = mouse_on && !mouse_p2, m2 = mouse_on && mouse_p2;

    uzebox_system sys (
        .clk(clk), .clk_pix(clk_pix), .clk_pix5(clk_pix), .rst(rst), .rst_pix(rst_pix),
        .lock_en(lock_en), .wd_seed(32'd0),
        .ld_we(ld_we), .ld_addr(ld_addr), .ld_data(ld_data),
        .pad1_buttons(m1 ? s1_btn : pad1_buttons),
        .pad1_connected(m1 ? s1_conn : pad1_connected),
        .pad2_buttons(m2 ? s1_btn : 16'd0), .pad2_connected(m2 ? s1_conn : 1'b0),
        .pad1_raw(m1 ? m_data : 1'b1), .pad2_raw(m2 ? m_data : kb_data),
        .pad1_mouse(m1 & s1_mouse), .pad2_mouse(m2 & s1_mouse),
        .pad1_direct(p1_direct), .pad2_direct(p2_direct),
        .pad_latch(avr_latch), .pad_clock(avr_clock),
        .sd_sck(sd_sck), .sd_mosi(sd_mosi), .sd_cs_n(sd_cs_n), .sd_miso(sd_miso),
        .sdram_cke(cke), .sdram_cs_n(cs_n), .sdram_ras_n(ras_n), .sdram_cas_n(cas_n),
        .sdram_we_n(we_n), .sdram_addr(a), .sdram_ba(ba), .sdram_dqm(dqm),
        .sdram_dq_out(dq_o), .sdram_dq_oe(dq_oe), .sdram_dq_in(dq_i),
        .tmds(), .tmds_clock(),
        .uart_tx(uart_tx), .uart_rx(uart_rx), .esp_rst_n(esp_rst_n),
        .led_sd(led_sd), .led_ram(led_ram), .video_locked(video_locked), .waiting(waiting),
        .dbg_istart(dbg_istart), .dbg_pc(dbg_pc), .cpu_ce(cpu_ce)
    );

    // SDRAM pin clock is the inverted controller clock
    sdram_model sdm (
        .clk(~clk), .cke(cke), .cs_n(cs_n), .ras_n(ras_n), .cas_n(cas_n), .we_n(we_n),
        .addr(a), .ba(ba), .dqm(dqm), .dq_in(dq_o), .dq_oe(dq_oe), .dq_out(dq_i),
        .errors(sdram_errors)
    );
endmodule

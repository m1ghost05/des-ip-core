// Self-test for the Real Digital Boolean board (XC7S50).
// LED0 blinking = encrypt and decrypt both correct; solid ON = failure.
// Hold BTN0 to reset (LED0 off), release to run again.
module des_top_boolean (
    input  clk,        // 100 MHz
    input  btn_rst,
    output led
);
    localparam [63:0] KEY = 64'h133457799BBCDFF1,
                      PT  = 64'h0123456789ABCDEF,
                      CT  = 64'h85E813540F0AB405;

    reg [1:0] sync = 2'b11;
    always @(posedge clk) sync <= {sync[0], btn_rst};
    wire rst_n = ~sync[1];

    reg        start, mode, finished, ok;
    reg [2:0]  st;
    wire       done;
    wire [63:0] out;

    des_core u_des (.clk(clk), .rst_n(rst_n), .start(start), .mode(mode),
                    .key(KEY), .data_in(mode ? CT : PT), .data_out(out), .done(done));

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            st <= 0; start <= 0; mode <= 0; finished <= 0; ok <= 1;
        end else case (st)
            0: begin start <= 1; st <= 1; end
            1: begin start <= 0; st <= 2; end
            2: if (done) begin
                   if (out !== (mode ? PT : CT)) ok <= 0;
                   if (mode) begin finished <= 1; st <= 4; end
                   else      begin mode <= 1; st <= 3; end
               end
            3: begin start <= 1; st <= 1; end
            default: st <= 4;
        endcase

    reg [25:0] blink = 0;
    always @(posedge clk) blink <= blink + 1;
    assign led = finished & (ok ? blink[25] : 1'b1);
endmodule

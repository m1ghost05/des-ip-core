// DES core: iterative architecture, one Feistel round per clock cycle.
//
// Usage:
//   - Set key, data_in and mode (0 = encrypt, 1 = decrypt), then pulse `start` for one cycle.
//   - After 16 clock cycles `done` goes high and data_out holds the result.
//   - `done` stays high until the next `start`.
module des_core (
    input         clk,
    input         rst_n,
    input         start,
    input         mode,
    input  [63:0] key,
    input  [63:0] data_in,
    output [63:0] data_out,
    output        done
);
    localparam IDLE = 2'd0, RUN = 2'd1, FIN = 2'd2;

    reg [1:0]  state;
    reg [3:0]  rnd;              // 0..15
    reg [31:0] l, r;

    // Initial permutation of the input block
    wire [63:0] ip_out;
    des_ip u_ip (.din(data_in), .dout(ip_out));

    // Key schedule: load on start, step once per round
    wire        ks_load = (state != RUN) && start;
    wire        ks_step = (state == RUN);
    wire [47:0] subkey;
    des_key_schedule u_ks (
        .clk(clk), .rst_n(rst_n), .load(ks_load), .step(ks_step),
        .mode(mode), .key(key), .subkey(subkey)
    );

    // Round function f(R, K) = P(S(E(R) xor K))
    wire [47:0] e_out;
    wire [47:0] s_in = e_out ^ subkey;
    wire [31:0] s_out, f_out;
    des_expand u_e (.din(r),     .dout(e_out));
    des_sboxes u_s (.din(s_in),  .dout(s_out));
    des_pbox   u_p (.din(s_out), .dout(f_out));

    // Final permutation of {R16, L16} (the halves are swapped after round 16)
    des_fp u_fp (.din({r, l}), .dout(data_out));

    assign done = (state == FIN);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            rnd   <= 4'd0;
            l     <= 32'd0;
            r     <= 32'd0;
        end else begin
            case (state)
                IDLE, FIN: begin
                    if (start) begin
                        l     <= ip_out[63:32];
                        r     <= ip_out[31:0];
                        rnd   <= 4'd0;
                        state <= RUN;
                    end
                end
                RUN: begin
                    l   <= r;
                    r   <= l ^ f_out;
                    rnd <= rnd + 4'd1;
                    if (rnd == 4'd15) state <= FIN;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule

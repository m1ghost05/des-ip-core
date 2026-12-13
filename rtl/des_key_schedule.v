// DES key schedule: produces one 48-bit subkey per round (iterative, 1 per clock).
//
// Usage:
//   1. Pulse `load` with `key` and `mode` set (mode 0 = encrypt, 1 = decrypt).
//   2. Round 1's subkey is available on `subkey` right away.
//   3. Pulse `step` once per round; `subkey` then holds the key for the round
//      being executed in that same cycle (round 1 .. round 16).
// Decryption uses the same registers but rotates RIGHT with shifts 0,1,2,2,2,2,2,2,1,2,2,2,2,2,2,1
// so the subkeys come out in the order K16 .. K1.
module des_key_schedule (
    input         clk,
    input         rst_n,
    input         load,       // load key, restart round counter
    input         step,       // advance to the next round
    input         mode,       // 0 = encrypt, 1 = decrypt (sampled on load)
    input  [63:0] key,
    output [47:0] subkey      // key for the round currently being computed
);
    // PC-1: 64 -> 56 (first 28 entries give C, last 28 give D)
    localparam [447:0] PC1 = {
        8'd57, 8'd49, 8'd41, 8'd33, 8'd25, 8'd17, 8'd9 , 8'd1 ,
        8'd58, 8'd50, 8'd42, 8'd34, 8'd26, 8'd18, 8'd10, 8'd2 ,
        8'd59, 8'd51, 8'd43, 8'd35, 8'd27, 8'd19, 8'd11, 8'd3 ,
        8'd60, 8'd52, 8'd44, 8'd36, 8'd63, 8'd55, 8'd47, 8'd39,
        8'd31, 8'd23, 8'd15, 8'd7 , 8'd62, 8'd54, 8'd46, 8'd38,
        8'd30, 8'd22, 8'd14, 8'd6 , 8'd61, 8'd53, 8'd45, 8'd37,
        8'd29, 8'd21, 8'd13, 8'd5 , 8'd28, 8'd20, 8'd12, 8'd4 
    };
    // PC-2: 56 -> 48
    localparam [383:0] PC2 = {
        8'd14, 8'd17, 8'd11, 8'd24, 8'd1 , 8'd5 , 8'd3 , 8'd28,
        8'd15, 8'd6 , 8'd21, 8'd10, 8'd23, 8'd19, 8'd12, 8'd4 ,
        8'd26, 8'd8 , 8'd16, 8'd7 , 8'd27, 8'd20, 8'd13, 8'd2 ,
        8'd41, 8'd52, 8'd31, 8'd37, 8'd47, 8'd55, 8'd30, 8'd40,
        8'd51, 8'd45, 8'd33, 8'd48, 8'd44, 8'd49, 8'd39, 8'd56,
        8'd34, 8'd53, 8'd46, 8'd42, 8'd50, 8'd36, 8'd29, 8'd32
    };

    reg [27:0] c, d;
    reg [3:0]  cnt;           // 0..15 = round - 1
    reg        dec;

    // PC-1 applied to the key
    wire [55:0] pc1_out;
    genvar i;
    generate
        for (i = 1; i <= 56; i = i + 1) begin : g_pc1
            assign pc1_out[56-i] = key[64 - PC1[(56-i)*8 +: 8]];
        end
    endgenerate

    // Shift amount for the current round
    reg [1:0] sh;
    always @(*) begin
        if (!dec) begin
            // encrypt: left shifts 1,1,2,2,2,2,2,2,1,2,2,2,2,2,2,1
            sh = (cnt == 4'd0 || cnt == 4'd1 || cnt == 4'd8 || cnt == 4'd15) ? 2'd1 : 2'd2;
        end else begin
            // decrypt: right shifts 0,1,2,2,2,2,2,2,1,2,2,2,2,2,2,1
            if (cnt == 4'd0)                                  sh = 2'd0;
            else if (cnt == 4'd1 || cnt == 4'd8 || cnt == 4'd15) sh = 2'd1;
            else                                              sh = 2'd2;
        end
    end

    // Rotated C and D for the current round
    reg [27:0] c_n, d_n;
    always @(*) begin
        case (sh)
            2'd0: begin c_n = c; d_n = d; end
            2'd1: begin
                if (!dec) begin c_n = {c[26:0], c[27]};    d_n = {d[26:0], d[27]};    end
                else      begin c_n = {c[0], c[27:1]};     d_n = {d[0], d[27:1]};     end
            end
            default: begin
                if (!dec) begin c_n = {c[25:0], c[27:26]}; d_n = {d[25:0], d[27:26]}; end
                else      begin c_n = {c[1:0], c[27:2]};   d_n = {d[1:0], d[27:2]};   end
            end
        endcase
    end

    // PC-2 applied to the rotated {C, D}
    wire [55:0] cd_n = {c_n, d_n};
    generate
        for (i = 1; i <= 48; i = i + 1) begin : g_pc2
            assign subkey[48-i] = cd_n[56 - PC2[(48-i)*8 +: 8]];
        end
    endgenerate

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            c   <= 28'd0;
            d   <= 28'd0;
            cnt <= 4'd0;
            dec <= 1'b0;
        end else if (load) begin
            c   <= pc1_out[55:28];
            d   <= pc1_out[27:0];
            cnt <= 4'd0;
            dec <= mode;
        end else if (step) begin
            c   <= c_n;
            d   <= d_n;
            cnt <= cnt + 4'd1;
        end
    end
endmodule

`timescale 1ns/1ps
// Full DES core testbench: 20 vectors, each encrypted and decrypted.
// Expected ciphertexts come from the verified reference model.
module tb_des_core;
    reg         clk = 0, rst_n = 0, start = 0, mode = 0;
    reg  [63:0] key = 0, data_in = 0;
    wire [63:0] data_out;
    wire        done;
    reg  [63:0] keys [0:19];
    reg  [63:0] pts  [0:19];
    reg  [63:0] cts  [0:19];
    integer i, errors, cycles;

    des_core dut (.clk(clk), .rst_n(rst_n), .start(start), .mode(mode),
                  .key(key), .data_in(data_in), .data_out(data_out), .done(done));

    always #5 clk = ~clk;

    task run(input m, input [63:0] k, input [63:0] d, input [63:0] expected);
        begin
            @(negedge clk); key = k; data_in = d; mode = m; start = 1;
            @(negedge clk); start = 0; cycles = 1;
            while (!done && cycles < 40) begin @(negedge clk); cycles = cycles + 1; end
            if (data_out !== expected || cycles != 17) begin
                $display("FAIL %0s key=%h in=%h got=%h expected=%h (cycles=%0d)",
                         m ? "dec" : "enc", k, d, data_out, expected, cycles);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        errors = 0;
        keys[0] = 64'h133457799BBCDFF1; pts[0] = 64'h0123456789ABCDEF; cts[0] = 64'h85E813540F0AB405;
        keys[1] = 64'h0E329232EA6D0D73; pts[1] = 64'h8787878787878787; cts[1] = 64'h0000000000000000;
        keys[2] = 64'h0101010101010101; pts[2] = 64'h95F8A5E5DD31D900; cts[2] = 64'h8000000000000000;
        keys[3] = 64'hFEDCBA9876543210; pts[3] = 64'h0123456789ABCDEF; cts[3] = 64'hED39D950FA74BCC4;
        keys[4] = 64'h51C9BC701E7EA419; pts[4] = 64'hF38B2FFC80A4DF5A; cts[4] = 64'hB2C081EF1F5B5E1E;
        keys[5] = 64'hA5AEC7978306D03B; pts[5] = 64'hF3F49249DC28FF90; cts[5] = 64'hF45653A132FED51E;
        keys[6] = 64'hE255ACCB1A466884; pts[6] = 64'hE512148239292D22; cts[6] = 64'h43F31FB86BF7B41D;
        keys[7] = 64'h9F19950499DD251D; pts[7] = 64'h6BAD6BE28E7AA6E9; cts[7] = 64'hA8BE5AE3236865B4;
        keys[8] = 64'h9293DE8FC88B2875; pts[8] = 64'hD7A7A3CC8C3D5F16; cts[8] = 64'hF8D7F903FE826FF6;
        keys[9] = 64'hC6CD75E9BB049A79; pts[9] = 64'h7DABE929C4A334BF; cts[9] = 64'hF320EB1883051BE4;
        keys[10] = 64'hC5E818FAC0433CBD; pts[10] = 64'h70EB9A0A96263AE6; cts[10] = 64'h1B9F55DCDD9F272C;
        keys[11] = 64'h00A61F933D6C51E3; pts[11] = 64'h14AA4E719D3C7DEC; cts[11] = 64'h23BBF31A7401029F;
        keys[12] = 64'h498893101C593AF5; pts[12] = 64'h1919E93AD11745AD; cts[12] = 64'h4339EFA6A90EB428;
        keys[13] = 64'h02F0EE99731C9452; pts[13] = 64'hE4163207D0944996; cts[13] = 64'h39804DADAB3663E5;
        keys[14] = 64'h7D836E77AF67D461; pts[14] = 64'h5071950EADEC6F11; cts[14] = 64'hD589DF41D62681F7;
        keys[15] = 64'h65B00A2D35D14880; pts[15] = 64'h59001AC9406329BC; cts[15] = 64'h971135E24D07916A;
        keys[16] = 64'hFFB88309FADB8908; pts[16] = 64'h5B4C8012EDE7BD0C; cts[16] = 64'hAA534FA0DAC52A14;
        keys[17] = 64'h60581CCACE1D62E0; pts[17] = 64'hBEF7E268FFE976AB; cts[17] = 64'h281D5CB57AE59C1F;
        keys[18] = 64'hA341738C837A7935; pts[18] = 64'hB91DDDD91389B372; cts[18] = 64'h36EA7632708B405C;
        keys[19] = 64'h16F4488157241955; pts[19] = 64'h89BE9C1C8EB5140F; cts[19] = 64'hFE6DF0D4B56690EF;
        #12 rst_n = 1;
        for (i = 0; i < 20; i = i + 1) begin
            run(1'b0, keys[i], pts[i], cts[i]);   // encrypt
            run(1'b1, keys[i], cts[i], pts[i]);   // decrypt
        end
        if (errors == 0) $display("PASS: all 20 encrypt + 20 decrypt tests correct");
        else             $display("%0d ERROR(S)", errors);
        $display("Example: key 133457799BBCDFF1, 0123456789ABCDEF -> %h", cts[0]);
        $finish;
    end
endmodule

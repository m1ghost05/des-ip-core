`timescale 1ns/1ps
// Testbench for des_key_schedule using key 133457799BBCDFF1.
// Expected subkeys come from the verified reference DES model.
module tb_des_key_schedule;
    reg         clk = 0, rst_n = 0, load = 0, step = 0, mode = 0;
    reg  [63:0] key = 64'h133457799BBCDFF1;
    wire [47:0] subkey;
    reg  [47:0] exp_enc [0:15];
    reg  [47:0] exp_dec [0:15];
    integer i, errors;

    des_key_schedule dut (.clk(clk), .rst_n(rst_n), .load(load), .step(step),
                          .mode(mode), .key(key), .subkey(subkey));

    always #5 clk = ~clk;

    task run(input m);
        begin
            @(negedge clk); mode = m; load = 1; step = 0;
            @(negedge clk); load = 0; step = 1;
            for (i = 0; i < 16; i = i + 1) begin
                #1;
                if (subkey !== (m ? exp_dec[i] : exp_enc[i])) begin
                    $display("FAIL %0s round %0d: got %h expected %h",
                             m ? "decrypt" : "encrypt", i+1, subkey,
                             m ? exp_dec[i] : exp_enc[i]);
                    errors = errors + 1;
                end
                @(negedge clk);
            end
            step = 0;
            if (errors == 0) $display("PASS %0s: all 16 subkeys correct", m ? "decrypt" : "encrypt");
        end
    endtask

    initial begin
        errors = 0;
        exp_enc[0] = 48'h1B02EFFC7072;
        exp_enc[1] = 48'h79AED9DBC9E5;
        exp_enc[2] = 48'h55FC8A42CF99;
        exp_enc[3] = 48'h72ADD6DB351D;
        exp_enc[4] = 48'h7CEC07EB53A8;
        exp_enc[5] = 48'h63A53E507B2F;
        exp_enc[6] = 48'hEC84B7F618BC;
        exp_enc[7] = 48'hF78A3AC13BFB;
        exp_enc[8] = 48'hE0DBEBEDE781;
        exp_enc[9] = 48'hB1F347BA464F;
        exp_enc[10] = 48'h215FD3DED386;
        exp_enc[11] = 48'h7571F59467E9;
        exp_enc[12] = 48'h97C5D1FABA41;
        exp_enc[13] = 48'h5F43B7F2E73A;
        exp_enc[14] = 48'hBF918D3D3F0A;
        exp_enc[15] = 48'hCB3D8B0E17F5;
        exp_dec[0] = 48'hCB3D8B0E17F5;
        exp_dec[1] = 48'hBF918D3D3F0A;
        exp_dec[2] = 48'h5F43B7F2E73A;
        exp_dec[3] = 48'h97C5D1FABA41;
        exp_dec[4] = 48'h7571F59467E9;
        exp_dec[5] = 48'h215FD3DED386;
        exp_dec[6] = 48'hB1F347BA464F;
        exp_dec[7] = 48'hE0DBEBEDE781;
        exp_dec[8] = 48'hF78A3AC13BFB;
        exp_dec[9] = 48'hEC84B7F618BC;
        exp_dec[10] = 48'h63A53E507B2F;
        exp_dec[11] = 48'h7CEC07EB53A8;
        exp_dec[12] = 48'h72ADD6DB351D;
        exp_dec[13] = 48'h55FC8A42CF99;
        exp_dec[14] = 48'h79AED9DBC9E5;
        exp_dec[15] = 48'h1B02EFFC7072;
        #12 rst_n = 1;
        run(0);
        run(1);
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d ERROR(S)", errors);
        $finish;
    end
endmodule

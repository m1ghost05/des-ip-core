`timescale 1ns/1ps
// One encryption (mode=0) then one decryption (mode=1) of the classic vector, for waveforms.
module tb_des_wave;
    reg clk = 0, rst_n = 0, start = 0, mode = 0;
    reg [63:0] key = 64'h133457799BBCDFF1, data_in = 64'h0123456789ABCDEF;
    wire [63:0] data_out;
    wire done;

    des_core dut (.clk(clk), .rst_n(rst_n), .start(start), .mode(mode),
                  .key(key), .data_in(data_in), .data_out(data_out), .done(done));

    always #5 clk = ~clk;

    task pulse; begin
        @(negedge clk); start = 1;
        @(negedge clk); start = 0;
        wait (done);
        repeat (2) @(negedge clk);
        $display("mode=%b in=%h out=%h", mode, data_in, data_out);
    end endtask

    initial begin
        $dumpfile("des_wave.vcd");
        $dumpvars(0, tb_des_wave);
        #12 rst_n = 1;
        pulse;
        mode = 1; data_in = 64'h85E813540F0AB405;
        pulse;
        $finish;
    end
endmodule

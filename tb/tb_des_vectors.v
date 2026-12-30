`timescale 1ns/1ps
// Encrypts and decrypts every vector in vectors/des_vectors.txt. Run from the repository root.
module tb_des_vectors;
    reg clk = 0, rst_n = 0, start = 0, mode = 0;
    reg [63:0] key, data_in, k, p, c;
    wire [63:0] data_out;
    wire done;
    integer fd, n = 0, errors = 0;

    des_core dut (.clk(clk), .rst_n(rst_n), .start(start), .mode(mode),
                  .key(key), .data_in(data_in), .data_out(data_out), .done(done));

    always #5 clk = ~clk;

    task run(input m, input [63:0] din, input [63:0] expected);
        begin
            @(negedge clk); mode = m; key = k; data_in = din; start = 1;
            @(negedge clk); start = 0;
            wait (done);
            if (data_out !== expected) begin
                errors = errors + 1;
                $display("FAIL vector %0d mode %b: got %h expected %h", n, m, data_out, expected);
            end
        end
    endtask

    initial begin
        fd = $fopen("vectors/des_vectors.txt", "r");
        if (fd == 0) begin $display("FAIL: cannot open vector file"); $finish; end
        #12 rst_n = 1;
        while ($fscanf(fd, "%h %h %h\n", k, p, c) == 3) begin
            run(0, p, c);
            run(1, c, p);
            n = n + 1;
        end
        $fclose(fd);
        if (errors == 0 && n > 0) $display("PASS: %0d vectors, encrypt and decrypt", n);
        else $display("FAIL: %0d errors in %0d vectors", errors, n);
        $finish;
    end
endmodule

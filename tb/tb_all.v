`timescale 1ns/1ps
// Compares every architecture against a golden a+b+cin.
// N=8: exhaustive. N>8: corner cases + 100,000 random vectors.
module tb_all #(parameter N = 8);
    reg  [N-1:0] a, b;
    reg          cin;
    wire [N-1:0] s0, s1, s2, s3, s4;
    wire         c0, c1, c2, c3, c4;

    rca       #(N)                    d0 (a, b, cin, s0, c0);
    cla       #(N)                    d1 (a, b, cin, s1, c1);
    csela     #(N, (N >= 16) ? 8 : 4) d2 (a, b, cin, s2, c2);
    addr_plus #(N)                    d3 (a, b, cin, s3, c3);
    generate
        if (N >= 16) begin : h
            cla_h #(N) d4 (a, b, cin, s4, c4);
        end else begin : nh
            assign s4 = s3;   // cla_h needs N = 16/32/64
            assign c4 = c3;
        end
    endgenerate

    wire [N:0] golden = a + b + cin;
    integer i, errors;

    task check;
        begin
            #1;
            if ({c0,s0} !== golden || {c1,s1} !== golden || {c2,s2} !== golden ||
                {c3,s3} !== golden || {c4,s4} !== golden) begin
                errors = errors + 1;
                if (errors < 10) $display("MISMATCH a=%h b=%h cin=%b golden=%h", a, b, cin, golden);
            end
        end
    endtask

    initial begin
        errors = 0;
        if (N <= 8) begin
            for (i = 0; i < (1 << (2*N + 1)); i = i + 1) begin
                {cin, a, b} = i; check;
            end
        end else begin
            a = 0;           b = 0;           cin = 0; check;
            a = {N{1'b1}};   b = 0;           cin = 1; check;
            a = {N{1'b1}};   b = {N{1'b1}};   cin = 1; check;
            a = {N{1'b1}};   b = 1;           cin = 0; check;
            for (i = 0; i < 100000; i = i + 1) begin
                a = {$random, $random}; b = {$random, $random}; cin = $random; check;
            end
        end
        $display("DONE N=%0d errors=%0d", N, errors);
        $finish;
    end
endmodule

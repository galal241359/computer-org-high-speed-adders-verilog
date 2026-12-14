// Carry-Select Adder: first block ripple, others duplicated (cin=0 / cin=1) + mux
module csela #(parameter N = 32, parameter B = 8) (
    input  [N-1:0] a, b,
    input          cin,
    output [N-1:0] sum,
    output         cout
);
    localparam K = N / B;
    wire [K:0] c;
    assign c[0] = cin;
    rca #(B) u0 (.a(a[B-1:0]), .b(b[B-1:0]), .cin(cin), .sum(sum[B-1:0]), .cout(c[1]));
    genvar k;
    generate
        for (k = 1; k < K; k = k + 1) begin : blk
            wire [B-1:0] s0, s1;
            wire co0, co1;
            rca #(B) r0 (.a(a[k*B +: B]), .b(b[k*B +: B]), .cin(1'b0), .sum(s0), .cout(co0));
            rca #(B) r1 (.a(a[k*B +: B]), .b(b[k*B +: B]), .cin(1'b1), .sum(s1), .cout(co1));
            assign sum[k*B +: B] = c[k] ? s1 : s0;
            assign c[k+1]        = c[k] ? co1 : co0;
        end
    endgenerate
    assign cout = c[K];
endmodule

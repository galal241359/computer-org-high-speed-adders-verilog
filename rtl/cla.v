// CLA-BR: 4-bit lookahead blocks, group carries ripple between blocks (N multiple of 4)
module cla #(parameter N = 32) (
    input  [N-1:0] a, b,
    input          cin,
    output [N-1:0] sum,
    output         cout
);
    localparam K = N / 4;
    wire [K:0] c;
    assign c[0] = cin;
    genvar k;
    generate
        for (k = 0; k < K; k = k + 1) begin : blk
            wire gg, pg, co;
            cla4 u (.a(a[4*k +: 4]), .b(b[4*k +: 4]), .cin(c[k]),
                    .sum(sum[4*k +: 4]), .gg(gg), .pg(pg), .cout(co));
            assign c[k+1] = gg | (pg & c[k]);
        end
    endgenerate
    assign cout = c[K];
endmodule

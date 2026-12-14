// CLA-H building block: two-level 16-bit lookahead adder
module cla16 (
    input  [15:0] a, b,
    input         cin,
    output [15:0] sum,
    output        gg, pg, cout
);
    wire [3:0] G, P, C;
    wire [3:0] cin_blk = {C[2:0], cin};
    genvar k;
    generate
        for (k = 0; k < 4; k = k + 1) begin : blk
            wire unused;
            cla4 u (.a(a[4*k +: 4]), .b(b[4*k +: 4]), .cin(cin_blk[k]),
                    .sum(sum[4*k +: 4]), .gg(G[k]), .pg(P[k]), .cout(unused));
        end
    endgenerate
    lcu4 l (.g(G), .p(P), .cin(cin), .c(C), .gg(gg), .pg(pg));
    assign cout = C[3];
endmodule

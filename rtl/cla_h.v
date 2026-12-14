// CLA-H: hierarchical lookahead for N = 16, 32, 64
module cla_h #(parameter N = 64) (
    input  [N-1:0] a, b,
    input          cin,
    output [N-1:0] sum,
    output         cout
);
    localparam K = N / 16;
    wire [K-1:0] G, P;
    wire [K-1:0] C;      // carry out of each 16-bit group
    wire [K-1:0] cin_g;  // carry into each 16-bit group
    genvar k;
    generate
        if (K == 1) begin : one
            wire gg, pg;
            cla16 u (.a(a), .b(b), .cin(cin), .sum(sum), .gg(gg), .pg(pg), .cout(cout));
        end else begin : many
            for (k = 0; k < K; k = k + 1) begin : grp
                wire co;
                cla16 u (.a(a[16*k +: 16]), .b(b[16*k +: 16]), .cin(cin_g[k]),
                         .sum(sum[16*k +: 16]), .gg(G[k]), .pg(P[k]), .cout(co));
            end
            if (K == 2) begin : l2
                assign C[0] = G[0] | (P[0] & cin);
                assign C[1] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & cin);
                assign cin_g = {C[0], cin};
            end else begin : l4
                wire gg, pg;
                lcu4 l (.g(G), .p(P), .cin(cin), .c(C), .gg(gg), .pg(pg));
                assign cin_g = {C[2:0], cin};
            end
            assign cout = C[K-1];
        end
    endgenerate
endmodule

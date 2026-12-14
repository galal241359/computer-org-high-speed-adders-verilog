// Lookahead unit for 4 groups. c[i] = carry OUT of group i.
module lcu4 (
    input  [3:0] g, p,
    input        cin,
    output [3:0] c,
    output       gg, pg
);
    assign c[0] = g[0] | (p[0] & cin);
    assign c[1] = g[1] | (p[1] & g[0]) | (p[1] & p[0] & cin);
    assign c[2] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0])
                       | (p[2] & p[1] & p[0] & cin);
    assign gg   = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1])
                       | (p[3] & p[2] & p[1] & g[0]);
    assign pg   = &p;
    assign c[3] = gg | (pg & cin);
endmodule

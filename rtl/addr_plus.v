// Vendor baseline: the '+' operator (Quartus infers the dedicated carry chain)
module addr_plus #(parameter N = 32) (
    input  [N-1:0] a, b,
    input          cin,
    output [N-1:0] sum,
    output         cout
);
    assign {cout, sum} = a + b + cin;
endmodule

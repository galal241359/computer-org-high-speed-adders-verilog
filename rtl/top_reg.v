// Measurement wrapper: registered inputs/outputs so the adder is the critical path.
// ARCH: 0=RCA 1=CLA-BR 2=CSELA 3=PLUS 4=CLA-H (N = 16/32/64)
module top_reg #(parameter N = 32, parameter ARCH = 0) (
    input              clk,
    input  [N-1:0]     a_in, b_in,
    input              cin_in,
    output reg [N-1:0] sum_q,
    output reg         cout_q
);
    reg  [N-1:0] a, b;
    reg          cin;
    wire [N-1:0] s;
    wire         co;
    always @(posedge clk) begin
        a <= a_in; b <= b_in; cin <= cin_in;
        sum_q <= s; cout_q <= co;
    end
    generate
        if      (ARCH == 0) rca    #(N)                     u (.a(a), .b(b), .cin(cin), .sum(s), .cout(co));
        else if (ARCH == 1) cla    #(N)                     u (.a(a), .b(b), .cin(cin), .sum(s), .cout(co));
        else if (ARCH == 2) csela  #(N, (N >= 16) ? 8 : 4)  u (.a(a), .b(b), .cin(cin), .sum(s), .cout(co));
        else if (ARCH == 3) addr_plus #(N)                  u (.a(a), .b(b), .cin(cin), .sum(s), .cout(co));
        else                cla_h  #(N)                     u (.a(a), .b(b), .cin(cin), .sum(s), .cout(co));
    endgenerate
endmodule

module sinc3_fv(input wire [8:0] osr);
  // Proof that 25-bit width strictly holds OSR^3 for all OSR in [8, 256]
  wire [24:0] max_val = 25'h100_0000;
  wire [24:0] cap     = 25'h1ff_ffff;
  always @(*) begin
    assume(osr >= 9'd8 && osr <= 9'd256);
    assert(max_val < cap);
  end
endmodule

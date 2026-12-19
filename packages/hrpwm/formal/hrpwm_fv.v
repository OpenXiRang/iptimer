module hrpwm_fv(input wire clk, input wire rst_n, input wire [15:0] duty, input wire [7:0] db, input wire tz_fault_n);
  reg [15:0] ctr;
  reg hi, lo;
  wire raw_hi = (ctr < duty);
  wire safe_hi = tz_fault_n && raw_hi && (ctr >= {8'd0, db});
  wire safe_lo = tz_fault_n && !raw_hi && (ctr >= (duty + {8'd0, db}));
  always @(posedge clk) begin
    if (!rst_n) begin ctr <= 0; hi <= 0; lo <= 0; end
    else begin
      ctr <= ctr + 16'd1;
      hi  <= safe_hi;
      lo  <= safe_lo && !safe_hi;
    end
  end
`ifdef FORMAL
  reg f_init = 0;
  always @(*) begin if (!f_init) assume(!rst_n); else assume(rst_n); end
  always @(posedge clk) begin
    f_init <= 1;
    if (f_init && rst_n) assert(!(hi && lo));
  end
`endif
endmodule

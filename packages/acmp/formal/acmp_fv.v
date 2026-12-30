`default_nettype none
module acmp_fv (
  input wire       clk,
  input wire       rst_n,
  input wire       en,
  input wire       fast_trip_en,
  input wire       win_en,
  input wire [5:0] vin,
  input wire [5:0] th_lo,
  input wire [5:0] th_hi,
  input wire [1:0] hyst,
  input wire       clr_pulse,
  input wire [3:0] blank_cycles
);
  reg       f_init = 1'b1;
  reg       hyst_st = 1'b0;
  reg [3:0] blank_cnt = 4'd0;
  reg       filt_out = 1'b0;
  reg       trip_latch = 1'b0;

  reg       prev_trip = 1'b0;
  reg       prev_clr = 1'b0;
  reg       prev_fast = 1'b0;
  reg       prev_raw = 1'b0;
  reg       prev_en = 1'b0;
  reg [3:0] prev_blank = 4'd0;
  reg [3:0] prev_cnt = 4'd0;
  reg       prev_valid = 1'b0;

  wire [6:0] lo_plus = {1'b0, th_lo} + {5'd0, hyst};
  wire [5:0] th_lo_hi = (lo_plus > 7'd63) ? 6'd63 : lo_plus[5:0];
  wire [5:0] th_lo_dn = (th_lo < {4'd0, hyst}) ? 6'd0 : (th_lo - {4'd0, hyst});
  wire [5:0] th_hi_dn = (th_hi < {4'd0, hyst}) ? 6'd0 : (th_hi - {4'd0, hyst});

  wire raw_single = hyst_st ? (vin >= th_lo_dn) : (vin >= th_lo_hi);
  wire raw_win    = hyst_st ? ((vin < th_lo_hi) || (vin > th_hi_dn)) : ((vin < th_lo) || (vin > th_hi));
  wire raw_comp   = win_en ? raw_win : raw_single;
  wire tz_fault_n = !((en && fast_trip_en && raw_comp) || trip_latch);

  always @(*) begin
    if (f_init) assume (!rst_n);
    else        assume (rst_n);
  end

  always @(posedge clk) begin
    f_init <= 1'b0;
    if (!rst_n) begin
      hyst_st    <= 1'b0;
      blank_cnt  <= 4'd0;
      filt_out   <= 1'b0;
      trip_latch <= 1'b0;
      prev_valid <= 1'b0;
    end else begin
      prev_valid <= 1'b1;
      prev_trip  <= trip_latch;
      prev_clr   <= clr_pulse;
      prev_fast  <= fast_trip_en;
      prev_raw   <= raw_comp;
      prev_en    <= en;
      prev_blank <= blank_cycles;
      prev_cnt   <= blank_cnt;

      // Zero-cycle trip-zone safety invariant
      if (en && fast_trip_en && raw_comp) assert (!tz_fault_n);
      if (trip_latch) assert (!tz_fault_n);

      // Hysteresis dead-band stability in single-threshold mode
      if (!win_en && !hyst_st && vin < th_lo_hi) assert (!raw_comp);
      if (!win_en && hyst_st && vin >= th_lo_dn) assert (raw_comp);

      if (clr_pulse) begin
        hyst_st    <= 1'b0;
        trip_latch <= 1'b0;
        filt_out   <= 1'b0;
        blank_cnt  <= 4'd0;
      end else if (en) begin
        hyst_st <= raw_comp;
        if (raw_comp) begin
          if (fast_trip_en || blank_cnt >= blank_cycles) begin
            filt_out   <= 1'b1;
            trip_latch <= 1'b1;
          end else begin
            blank_cnt <= blank_cnt + 4'd1;
          end
        end else begin
          blank_cnt <= 4'd0;
          filt_out  <= 1'b0;
        end
      end else begin
        hyst_st   <= 1'b0;
        blank_cnt <= 4'd0;
        filt_out  <= 1'b0;
      end

      if (prev_valid) begin
        if (prev_trip && !prev_clr)
          assert (trip_latch);
        if (prev_en && !prev_clr && prev_raw && prev_fast)
          assert (trip_latch);
        if (prev_en && !prev_clr && prev_raw && !prev_fast && (prev_cnt < prev_blank) && !prev_trip)
          assert (!trip_latch);
      end
    end
  end
endmodule

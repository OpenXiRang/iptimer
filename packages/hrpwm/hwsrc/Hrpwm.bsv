package Hrpwm;

import RegIf::*;
import TechAbi::*;

interface HrpwmIfc;
  method Action step(Bit#(16) duty, Bit#(8) deadBand, Bool tzFaultN);
  method Bool   pwmHi;
  method Bool   pwmLo;
endinterface

interface HrpwmFullIfc;
  method Action   step(Bit#(16) duty, Bit#(8) dbRise, Bit#(8) dbFall, Bool tzFaultN);
  method Action   setMode(Bool centerAligned, Bit#(4) fineFrac);
  method Action   clearStickyFault;
  method Bool     pwmHi;
  method Bool     pwmLo;
  method Bool     adcSocTrigger;
  method Bool     stickyFault;
  method Bit#(4)  fineCode;
  method Bit#(16) fineThermometer;
endinterface

// Center-aligned / up-counting complementary HRPWM with asymmetric dead-band, ADC mid-pulse trigger,
// Trip-Zone zero-cycle fault clamp, and TechDelayLineIfc fine-edge thermometer output.
module mkHrpwmFull#(Bit#(16) period)(HrpwmFullIfc);
  Reg#(Bit#(16)) ctr      <- mkReg(0);
  Reg#(Bool)     dirDown  <- mkReg(False);
  Reg#(Bool)     centerR  <- mkReg(False);
  Reg#(Bit#(4))  fineR    <- mkReg(0);
  Reg#(Bool)     hiR      <- mkReg(False);
  Reg#(Bool)     loR      <- mkReg(False);
  Reg#(Bool)     socR     <- mkReg(False);
  Reg#(Bool)     tzStickR <- mkReg(False);

  method Action step(Bit#(16) duty, Bit#(8) dbRise, Bit#(8) dbFall, Bool tzFaultN);
    Bit#(16) effPer = (period == 0) ? 16'd1 : period;
    if (centerR) begin
      if (!dirDown) begin
        if (ctr + 1 >= effPer) begin ctr <= ctr - 1; dirDown <= True; end
        else ctr <= ctr + 1;
      end else begin
        if (ctr == 0) begin ctr <= 1; dirDown <= False; end
        else ctr <= ctr - 1;
      end
    end else begin
      ctr <= (ctr + 1 >= effPer) ? 0 : (ctr + 1);
      dirDown <= False;
    end
    Bit#(16) dbr = zeroExtend(dbRise);
    Bit#(16) dbf = zeroExtend(dbFall);
    Bool rawHi = (ctr < duty);
    Bool safeHi = tzFaultN && !tzStickR && rawHi && (ctr >= dbr);
    Bool safeLo = tzFaultN && !tzStickR && !rawHi && (ctr >= duty + dbf);
    hiR <= safeHi;
    loR <= safeLo && !safeHi;
    socR <= (ctr == 0) || (ctr == (effPer >> 1));
    if (!tzFaultN) tzStickR <= True;
  endmethod

  method Action setMode(Bool centerAligned, Bit#(4) fineFrac);
    centerR <= centerAligned;
    fineR   <= fineFrac;
  endmethod

  method Action clearStickyFault;
    tzStickR <= False;
  endmethod

  method Bool    pwmHi         = hiR;
  method Bool    pwmLo         = loR;
  method Bool    adcSocTrigger = socR;
  method Bool    stickyFault   = tzStickR;
  method Bit#(4) fineCode      = fineR;
  method Bit#(16) fineThermometer;
    Bit#(16) m = 0;
    for (Integer i = 0; i < 16; i = i + 1)
      if (fromInteger(i) <= fineR) m[i] = 1'b1;
    return m;
  endmethod
endmodule

module mkHrpwm#(Bit#(16) period)(HrpwmIfc);
  HrpwmFullIfc core <- mkHrpwmFull(period);
  method Action step(Bit#(16) duty, Bit#(8) deadBand, Bool tzFaultN) = core.step(duty, deadBand, deadBand, tzFaultN);
  method Bool   pwmHi = core.pwmHi;
  method Bool   pwmLo = core.pwmLo;
endmodule

typedef struct { Bit#(0) none; } HrpwmCfg;

interface HrpwmNodeIfc#(numeric type aw, numeric type dw);
  interface RegIf#(aw, dw) regs;
endinterface

module mkHrpwmNode#(HrpwmCfg cfg)(HrpwmNodeIfc#(aw, dw))
    provisos (Add#(a__, 8, aw), Add#(b__, 32, dw));
  HrpwmFullIfc core <- mkHrpwmFull(16'd1000);
  interface RegIf regs;
    method ActionValue#(RegRsp#(dw)) access(RegReq#(aw, dw) r);
      Bit#(8) off = truncate(r.addr);
      Bit#(32) wd = truncate(r.wdata);
      Bit#(32) rd = 0;
      Bool err = False;
      if (r.write) begin
        case (off)
          8'h00: core.step(wd[15:0], wd[23:16], wd[23:16], wd[24] == 1);
          8'h04: core.setMode(wd[0] == 1, wd[4:1]);
          8'h08: core.clearStickyFault;
          default: err = True;
        endcase
      end else begin
        case (off)
          8'h00: rd = {28'd0, pack(core.stickyFault), pack(core.adcSocTrigger), pack(core.pwmLo), pack(core.pwmHi)};
          8'h04: rd = {12'd0, core.fineThermometer, core.fineCode};
          default: err = True;
        endcase
      end
      return RegRsp { rdata: zeroExtend(rd), err: err };
    endmethod
  endinterface
endmodule

endpackage

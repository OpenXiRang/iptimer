package Hrpwm;

interface HrpwmIfc;
  method Action step(Bit#(16) duty, Bit#(8) deadBand, Bool tzFaultN);
  method Bool   pwmHi;
  method Bool   pwmLo;
endinterface

module mkHrpwm#(Bit#(16) period)(HrpwmIfc);
  Reg#(Bit#(16)) ctr <- mkReg(0);
  Reg#(Bool)     hiR <- mkReg(False);
  Reg#(Bool)     loR <- mkReg(False);

  method Action step(Bit#(16) duty, Bit#(8) deadBand, Bool tzFaultN);
    Bit#(16) nc = (ctr + 1 >= period) ? 0 : (ctr + 1);
    ctr <= nc;
    Bit#(16) db = zeroExtend(deadBand);
    Bool rawHi = (ctr < duty);
    Bool safeHi = tzFaultN && rawHi && (ctr >= db);
    Bool safeLo = tzFaultN && !rawHi && (ctr >= duty + db);
    hiR <= safeHi;
    loR <= safeLo && !safeHi;
  endmethod
  method Bool pwmHi = hiR;
  method Bool pwmLo = loR;
endmodule
import RegIf::*;

typedef struct { Bit#(0) none; } HrpwmCfg;

interface HrpwmNodeIfc#(numeric type aw, numeric type dw);
  interface RegIf#(aw, dw) regs;
endinterface

module mkHrpwmNode#(HrpwmCfg cfg)(HrpwmNodeIfc#(aw, dw))
    provisos (Add#(a__, 8, aw), Add#(b__, 32, dw));
  HrpwmIfc core <- mkHrpwm(16'd1000);
  interface RegIf regs;
    method ActionValue#(RegRsp#(dw)) access(RegReq#(aw, dw) r);
      Bit#(8) off = truncate(r.addr);
      Bit#(32) wd = truncate(r.wdata);
      Bit#(32) rd = 0;
      Bool err = False;
      if (r.write) begin
        if (off == 8'h00) core.step(wd[15:0], wd[23:16], wd[24] == 1);
        else err = True;
      end else begin
        if (off == 8'h00) rd = {30'd0, pack(core.pwmLo), pack(core.pwmHi)};
        else err = True;
      end
      return RegRsp { rdata: zeroExtend(rd), err: err };
    endmethod
  endinterface
endmodule
endpackage


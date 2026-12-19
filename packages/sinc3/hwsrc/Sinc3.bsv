package Sinc3;

interface Sinc3Ifc;
  method Action    pushBit(Bool din, Bool decimatePulse);
  method Bit#(25)  sampleOut;
  method Bool      overRange;
endinterface

module mkSinc3#(Bit#(25) tripHigh)(Sinc3Ifc);
  Reg#(Bit#(25)) acc1 <- mkReg(0);
  Reg#(Bit#(25)) acc2 <- mkReg(0);
  Reg#(Bit#(25)) acc3 <- mkReg(0);
  Reg#(Bit#(25)) d1   <- mkReg(0);
  Reg#(Bit#(25)) d2   <- mkReg(0);
  Reg#(Bit#(25)) d3   <- mkReg(0);
  Reg#(Bit#(25)) outR <- mkReg(0);

  method Action pushBit(Bool din, Bool decimatePulse);
    Bit#(25) x  = din ? 25'd1 : 25'd0;
    Bit#(25) a1 = acc1 + x;
    Bit#(25) a2 = acc2 + a1;
    Bit#(25) a3 = acc3 + a2;
    acc1 <= a1; acc2 <= a2; acc3 <= a3;
    if (decimatePulse) begin
      Bit#(25) c1 = a3 - d1; d1 <= a3;
      Bit#(25) c2 = c1 - d2; d2 <= c1;
      Bit#(25) c3 = c2 - d3; d3 <= c2;
      outR <= c3;
    end
  endmethod
  method Bit#(25) sampleOut = outR;
  method Bool overRange = outR > tripHigh;
endmodule
import RegIf::*;

typedef struct { Bit#(0) none; } Sinc3Cfg;

interface Sinc3NodeIfc#(numeric type aw, numeric type dw);
  interface RegIf#(aw, dw) regs;
endinterface

module mkSinc3Node#(Sinc3Cfg cfg)(Sinc3NodeIfc#(aw, dw))
    provisos (Add#(a__, 8, aw), Add#(b__, 32, dw));
  Sinc3Ifc core <- mkSinc3(25'd16777215);
  interface RegIf regs;
    method ActionValue#(RegRsp#(dw)) access(RegReq#(aw, dw) r);
      Bit#(8) off = truncate(r.addr);
      Bit#(32) wd = truncate(r.wdata);
      Bit#(32) rd = 0;
      Bool err = False;
      if (r.write) begin
        if (off == 8'h00) core.pushBit(wd[0] == 1, wd[1] == 1);
        else err = True;
      end else begin
        if (off == 8'h00) rd = {6'd0, pack(core.overRange), core.sampleOut};
        else err = True;
      end
      return RegRsp { rdata: zeroExtend(rd), err: err };
    endmethod
  endinterface
endmodule
endpackage


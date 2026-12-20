package Sinc3;

import RegIf::*;

interface Sinc3Ifc;
  method Action   pushBit(Bool din, Bool decimatePulse);
  method Bit#(25) sampleOut;
  method Bool     overRange;
endinterface

interface Sinc3FullIfc;
  method Action   pushBit(Bool din, Bool decimatePulse);
  method Action   setOsr(Bit#(9) osr);
  method Action   setWindow(Bit#(25) tripLow, Bit#(25) tripHigh);
  method Action   clearFault;
  method Bit#(25) sampleOut;
  method Bool     overRange;
  method Bool     underRange;
  method Bool     faultLatched;
endinterface

// 3rd-order SINC3 decimation filter with configurable OSR (8..256), exact 25-bit modulo arithmetic,
// and dual window trip comparator with sticky fault IRQ flag.
module mkSinc3Full#(Bit#(25) initLow, Bit#(25) initHigh)(Sinc3FullIfc);
  Reg#(Bit#(25)) acc1   <- mkReg(0);
  Reg#(Bit#(25)) acc2   <- mkReg(0);
  Reg#(Bit#(25)) acc3   <- mkReg(0);
  Reg#(Bit#(25)) d1     <- mkReg(0);
  Reg#(Bit#(25)) d2     <- mkReg(0);
  Reg#(Bit#(25)) d3     <- mkReg(0);
  Reg#(Bit#(25)) outR   <- mkReg(0);
  Reg#(Bit#(9))  osrR   <- mkReg(9'd64);
  Reg#(Bit#(9))  divCnt <- mkReg(0);
  Reg#(Bit#(25)) loR    <- mkReg(initLow);
  Reg#(Bit#(25)) hiR    <- mkReg(initHigh);
  Reg#(Bool)     fltR   <- mkReg(False);

  method Action pushBit(Bool din, Bool decimatePulse);
    Bit#(25) x  = din ? 25'd1 : 25'd0;
    Bit#(25) a1 = acc1 + x;
    Bit#(25) a2 = acc2 + a1;
    Bit#(25) a3 = acc3 + a2;
    acc1 <= a1; acc2 <= a2; acc3 <= a3;
    Bool doDec = decimatePulse || (divCnt + 9'd1 >= osrR);
    divCnt <= doDec ? 9'd0 : (divCnt + 9'd1);
    if (doDec) begin
      Bit#(25) c1 = a3 - d1; d1 <= a3;
      Bit#(25) c2 = c1 - d2; d2 <= c1;
      Bit#(25) c3 = c2 - d3; d3 <= c2;
      outR <= c3;
      if (c3 > hiR || c3 < loR) fltR <= True;
    end
  endmethod

  method Action setOsr(Bit#(9) osr);
    osrR <= (osr < 9'd8) ? 9'd8 : ((osr > 9'd256) ? 9'd256 : osr);
  endmethod

  method Action setWindow(Bit#(25) tripLow, Bit#(25) tripHigh);
    loR <= tripLow;
    hiR <= tripHigh;
  endmethod

  method Action clearFault;
    fltR <= False;
  endmethod

  method Bit#(25) sampleOut    = outR;
  method Bool     overRange    = outR > hiR;
  method Bool     underRange   = outR < loR;
  method Bool     faultLatched = fltR;
endmodule

module mkSinc3#(Bit#(25) tripHigh)(Sinc3Ifc);
  Sinc3FullIfc core <- mkSinc3Full(25'd0, tripHigh);
  method Action   pushBit(Bool din, Bool decimatePulse) = core.pushBit(din, decimatePulse);
  method Bit#(25) sampleOut = core.sampleOut;
  method Bool     overRange = core.overRange;
endmodule

typedef struct { Bit#(0) none; } Sinc3Cfg;

interface Sinc3NodeIfc#(numeric type aw, numeric type dw);
  interface RegIf#(aw, dw) regs;
endinterface

module mkSinc3Node#(Sinc3Cfg cfg)(Sinc3NodeIfc#(aw, dw))
    provisos (Add#(a__, 8, aw), Add#(b__, 32, dw));
  Sinc3FullIfc core <- mkSinc3Full(25'd0, 25'd16777215);
  interface RegIf regs;
    method ActionValue#(RegRsp#(dw)) access(RegReq#(aw, dw) r);
      Bit#(8) off = truncate(r.addr);
      Bit#(32) wd = truncate(r.wdata);
      Bit#(32) rd = 0;
      Bool err = False;
      if (r.write) begin
        case (off)
          8'h00: core.pushBit(wd[0] == 1, wd[1] == 1);
          8'h04: core.setOsr(wd[8:0]);
          8'h08: core.setWindow(wd[24:0], 25'd16777215);
          8'h0c: core.clearFault;
          default: err = True;
        endcase
      end else begin
        case (off)
          8'h00: rd = {4'd0, pack(core.faultLatched), pack(core.underRange), pack(core.overRange), core.sampleOut};
          default: err = True;
        endcase
      end
      return RegRsp { rdata: zeroExtend(rd), err: err };
    endmethod
  endinterface
endmodule

endpackage

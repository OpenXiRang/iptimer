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
endpackage

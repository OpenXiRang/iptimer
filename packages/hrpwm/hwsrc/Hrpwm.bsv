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
endpackage

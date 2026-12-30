"""acmp behavior testbench: hysteresis dead-band, window mode, glitch blanking, tzFaultN, and W1C clear."""
import json
import pathlib
import sys

out = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
out.mkdir(parents=True, exist_ok=True)
cfg = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}
label = cfg.get("label", "")
k = cfg.get("knobs") or {}
channels = int(k.get("channels", 2))
win_mode = bool(k.get("windowMode", True))
vin_w = channels * 6

txt = f"""package Acmp{label}Tb;

import ConfigReg::*;
import RegIf::*;
import Acmp::*;

(* synthesize *)
module mkAcmp{label}Tb(Empty);
  AcmpIfc#(8, 32, {channels}) dut <- mkAcmp(AcmpCfg {{ windowMode: {str(win_mode).title()} }});
  Reg#(Bit#(12)) cyc <- mkConfigReg(0);
  Reg#(Bit#({vin_w})) vinR <- mkConfigReg(0);
  Reg#(Bool) bad <- mkReg(False);

  rule tick;
    cyc <= cyc + 1;
    if (cyc > 600) begin $display("TIMEOUT"); $finish(1); end
  endrule

  rule drive_vin;
    dut.pins.vinIn(vinR);
  endrule

  rule step (cyc >= 2 && cyc[0] == 0);
    Bool failNow = False;
    case (cyc >> 1)
      1: begin
        let x <- dut.regs.access(RegReq {{ addr: 8'hF4, write: False, wdata: 0, wstrb: 4'hF }});
        if (x.rdata != 32'h0600_0091) begin $display("FAIL arch_id=%08h", x.rdata); failNow = True; end
      end
      2: begin
        // th_lo=0x20 (32), th_hi=0x30 (48)
        let _ <- dut.regs.access(RegReq {{ addr: 8'h04, write: True, wdata: 32'h0000_3020, wstrb: 4'hF }});
      end
      3: begin
        // en=1, irq_en=1, hyst=2, blank_cycles=3 -> 0x0349
        let _ <- dut.regs.access(RegReq {{ addr: 8'h00, write: True, wdata: 32'h0000_0349, wstrb: 4'hF }});
        vinR <= zeroExtend(6'd33); // below th_lo + hyst (34): must NOT trip
      end
      6: begin
        if (dut.irq || !dut.pins.tzFaultN) begin $display("FAIL hyst_deadband irq=%0d tzN=%0d", dut.irq, dut.pins.tzFaultN); failNow = True; end
        vinR <= zeroExtend(6'd40); // above 34 -> starts blanking counter
      end
      7: begin
        // Only 1-2 cycles high (< blank_cycles=3): must NOT trip
        if (dut.irq) begin $display("FAIL glitch_blank"); failNow = True; end
        vinR <= zeroExtend(6'd10); // drop glitch before blanking expires
      end
      9: begin
        if (dut.irq) begin $display("FAIL glitch_latch"); failNow = True; end
        vinR <= zeroExtend(6'd40); // sustained high
      end
      16: begin
        if (!dut.irq || dut.pins.tzFaultN) begin $display("FAIL sustained_trip irq=%0d tzN=%0d", dut.irq, dut.pins.tzFaultN); failNow = True; end
        let _ <- dut.regs.access(RegReq {{ addr: 8'h0C, write: True, wdata: 32'h1, wstrb: 4'hF }});
        vinR <= zeroExtend(6'd10);
      end
      18: begin
        if (dut.irq || !dut.pins.tzFaultN) begin $display("FAIL clr"); failNow = True; end
        if ({str(win_mode).title()}) begin
          // Window mode: fast_trip_en=1, win_en=1, en=1, irq_en=1 -> 0x1B
          let _ <- dut.regs.access(RegReq {{ addr: 8'h00, write: True, wdata: 32'h0000_001B, wstrb: 4'hF }});
          vinR <= zeroExtend(6'd52); // > th_hi (48) -> instant trip!
        end
      end
      21: begin
        if ({str(win_mode).title()}) begin
          if (!dut.irq || dut.pins.tzFaultN) begin $display("FAIL win_hi_trip"); failNow = True; end
        end
        if (bad || failNow) $finish(1);
        $display("PASS acmp");
        $finish(0);
      end
    endcase
    if (failNow) bad <= True;
  endrule
endmodule
endpackage
"""
(out / f"Acmp{label}Tb.bsv").write_text(txt, encoding="utf-8", newline="\n")

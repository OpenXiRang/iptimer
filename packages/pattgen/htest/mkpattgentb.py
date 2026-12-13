"""Pattgen behavioral testbench: serial pulse count, done status, and IRQ."""
import json
import pathlib
import sys

out = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
out.mkdir(parents=True, exist_ok=True)
cfg = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}
label = cfg.get("label", "")
k = cfg.get("knobs") or {}
ch = int(k.get("channels", 2))
inv = bool(k.get("invertPol", True))

(out / f"Pattgen{label}Tb.bsv").write_text(f'''package Pattgen{label}Tb;

import ConfigReg::*;
import RegIf::*;
import Pattgen::*;

(* synthesize *)
module mkPattgen{label}Tb(Empty);
  PattgenIfc#(8, 32, {ch}) dut <- mkPattgen(PattgenCfg {{ invertPol: {str(inv).title()} }});
  Reg#(Bit#(8)) step <- mkConfigReg(0);
  Reg#(Bool) bad <- mkConfigReg(False);
  Reg#(Bool) irqObs <- mkConfigReg(False);
  Reg#(Bit#(16)) wdCyc <- mkConfigReg(0);

  rule watchdog;
    wdCyc <= wdCyc + 1;
    if (wdCyc > 500) begin $display("FAIL TIMEOUT PattgenTb"); $finish(1); end
  endrule

  rule obs_irq;
    irqObs <= dut.irq;
  endrule

  rule run;
    Bool failNow = False;
    case (step)
      0: noAction;
      1: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h00, write: True, wdata: 32'h3, wstrb: 4'hF }});
      end
      2: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h04, write: True, wdata: 32'd1, wstrb: 4'hF }}); // prediv=1
      end
      3: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h08, write: True, wdata: 32'hA, wstrb: 4'hF }}); // 4'b1010
      end
      4: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h0C, write: True, wdata: 32'h0000_0003, wstrb: 4'hF }}); // len=4, rep=1
      end
      5: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h10, write: True, wdata: 32'h1, wstrb: 4'hF }}); // start
      end
      18: begin
        let st <- dut.regs.access(RegReq {{ addr: 8'h18, write: False, wdata: 0, wstrb: 4'hF }});
        let po <- dut.regs.access(RegReq {{ addr: 8'h14, write: False, wdata: 0, wstrb: 4'hF }});
        if (!irqObs || st.rdata[0] != 1'b1 || po.rdata[11:4] != 8'd4) begin
          $display("FAIL patt st=%08h po=%08h irq=%b", st.rdata, po.rdata, irqObs);
          failNow = True;
        end
      end
      default: if (step >= 20) begin
        if (bad || failNow) $finish(1);
        else begin $display("PASS PattgenTb"); $finish(0); end
      end
    endcase
    if (failNow) bad <= True;
    step <= step + 1;
  endrule
endmodule

endpackage
''', encoding="utf-8", newline="\n")

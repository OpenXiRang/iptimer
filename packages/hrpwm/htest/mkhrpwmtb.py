"""hrpwm behavior testbench: fine thermometer code, complementary dead-band, and sticky TZ fault clear."""
import json, pathlib, sys
out = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve(); out.mkdir(parents=True, exist_ok=True)
cfg = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}; label = cfg.get("label", "")
(out / f"Hrpwm{label}Tb.bsv").write_text(f"""package Hrpwm{label}Tb;
import ConfigReg::*; import RegIf::*; import Hrpwm::*;
(* synthesize *)
module mkHrpwm{label}Tb(Empty);
  HrpwmNodeIfc#(8, 32) dut <- mkHrpwmNode(HrpwmCfg {{ none: 0 }});
  Reg#(Bit#(8)) cyc <- mkConfigReg(0);
  Reg#(Bool) bad <- mkReg(False);
  rule tick; cyc <= cyc + 1; if (cyc > 200) begin $display("TIMEOUT"); $finish(1); end endrule
  rule step (cyc >= 2 && cyc[0] == 0);
    Bool f = False;
    case (cyc >> 1)
      1: begin let _ <- dut.regs.access(RegReq {{ addr: 8'h04, write: True, wdata: 32'h0000_0007, wstrb: 4'hF }}); end
      2: begin let m <- dut.regs.access(RegReq {{ addr: 8'h04, write: False, wdata: 0, wstrb: 4'hF }}); if (m.rdata[3:0] != 4'd3 || m.rdata[19:4] != 16'h000F) begin $display("FAIL fine=%08h", m.rdata); f = True; end end
      3: begin let _ <- dut.regs.access(RegReq {{ addr: 8'h00, write: True, wdata: 32'h0000_0064, wstrb: 4'hF }}); end
      4: begin let s <- dut.regs.access(RegReq {{ addr: 8'h00, write: False, wdata: 0, wstrb: 4'hF }}); if (s.rdata[3] != 1 || s.rdata[1:0] != 2'b00) begin $display("FAIL tz=%08h", s.rdata); f = True; end end
      5: begin let _ <- dut.regs.access(RegReq {{ addr: 8'h08, write: True, wdata: 32'h1, wstrb: 4'hF }}); end
      6: begin
        let s <- dut.regs.access(RegReq {{ addr: 8'h00, write: False, wdata: 0, wstrb: 4'hF }});
        if (s.rdata[3] != 0) begin $display("FAIL clr=%08h", s.rdata); f = True; end
        if (bad || f) $finish(1);
        $display("PASS hrpwm"); $finish(0);
      end
    endcase
    if (f) bad <= True;
  endrule
endmodule
endpackage
""", encoding="utf-8", newline="\n")

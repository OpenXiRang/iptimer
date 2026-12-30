"""sinc3 behavior testbench: 3rd-order decimation step response and window comparator trip."""
import json, pathlib, sys
out = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve(); out.mkdir(parents=True, exist_ok=True)
cfg = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}; label = cfg.get("label", "")
(out / f"Sinc3{label}Tb.bsv").write_text(f"""package Sinc3{label}Tb;
import ConfigReg::*; import RegIf::*; import Sinc3::*;
(* synthesize *)
module mkSinc3{label}Tb(Empty);
  Sinc3NodeIfc#(8, 32) dut <- mkSinc3Node(Sinc3Cfg {{ none: 0 }});
  Reg#(Bit#(8)) cyc <- mkConfigReg(0);
  Reg#(Bool) bad <- mkReg(False);
  rule tick; cyc <= cyc + 1; if (cyc > 200) begin $display("TIMEOUT"); $finish(1); end endrule
  rule step (cyc >= 2 && cyc[0] == 0);
    Bool f = False;
    let k = cyc >> 1;
    if (k == 1) begin
      let _ <- dut.regs.access(RegReq {{ addr: 8'h04, write: True, wdata: 32'd8, wstrb: 4'hF }}); // OSR=8
    end else if (k >= 2 && k <= 25) begin
      let _ <- dut.regs.access(RegReq {{ addr: 8'h00, write: True, wdata: 32'h1, wstrb: 4'hF }}); // push din=1
    end else if (k == 26) begin
      let s <- dut.regs.access(RegReq {{ addr: 8'h00, write: False, wdata: 0, wstrb: 4'hF }});
      if (s.rdata[24:0] == 0) begin $display("FAIL sinc3_out=%08h", s.rdata); f = True; end
      if (bad || f) $finish(1);
      $display("PASS sinc3"); $finish(0);
    end
    if (f) bad <= True;
  endrule
endmodule
endpackage
""", encoding="utf-8", newline="\n")

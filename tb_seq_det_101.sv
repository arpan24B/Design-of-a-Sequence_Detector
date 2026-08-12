//-----------------------------------------------------------------------------
//
// Title       : tb_seq_det_101
// Design      : seq_det_101
// Author      : DSPL
// Company     : DRDO
//
//-----------------------------------------------------------------------------
//
// File        : c:/My_Designs/Sequence_Detecto/seq_det_101/src/tb_seq_det_101.v
// Generated   : Mon May 18 10:45:51 2026
// From        : Interface description file
// By          : ItfToHdl ver. 1.0
//
//-----------------------------------------------------------------------------
//
// Description : 
//
//-----------------------------------------------------------------------------

`timescale 1ns / 1ns

//{{ Section below this comment is automatically maintained
//    and may be overwritten
//{module {tb_seq_det_101}}

module tb_seq_det_101;

  reg  clk, reset, din;
  wire match;

  seq_det_101 dut (
    .clk   (clk),
    .reset (reset),
    .din   (din),
    .match (match)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  integer pass, fail;

  // Applies bit BEFORE posedge, samples AFTER - registered output is stable
  task send_bit;
    input b;
    begin
      din = b;
      @(posedge clk); #1;
    end
  endtask

  task do_reset;
    begin
      din   = 0;
      reset = 1;
      @(posedge clk); #1;
      @(posedge clk); #1;
      reset = 0;
      @(posedge clk); #1;
    end
  endtask

  initial begin
    pass = 0; fail = 0;

    // ?? T1: Basic 101 ? match fires after 3rd bit clocked in ????????????
    do_reset;
    send_bit(1); send_bit(0); send_bit(1);
    // After send_bit(1) returns, we are 1 cycle past the '1'
    // registered match_q is now valid - sample immediately
    if (match === 1) begin
      $display("[PASS] T1: Basic 101 detected");
      pass = pass + 1;
    end else begin
      $display("[FAIL] T1: Expected match=1, got %b", match);
      fail = fail + 1;
    end
    din = 0;
    @(posedge clk); #1;
    @(posedge clk); #1;

    // ?? T2: 100 ? no match ???????????????????????????????????????????????
    do_reset;
    send_bit(1); send_bit(0); send_bit(0);
    if (match === 0) begin
      $display("[PASS] T2: 100 correctly gives no match");
      pass = pass + 1;
    end else begin
      $display("[FAIL] T2: Expected match=0 on 100, got %b", match);
      fail = fail + 1;
    end
    din = 0;
    @(posedge clk); #1;

    // ?? T3: Overlapping 10101 ? two matches ?????????????????????????????
    do_reset;
    // First 101
    send_bit(1); send_bit(0); send_bit(1);
    if (match === 1) begin
      $display("[PASS] T3a: First match in 10101 detected");
      pass = pass + 1;
    end else begin
      $display("[FAIL] T3a: First match in 10101 not detected, got %b", match);
      fail = fail + 1;
    end
    // Overlapping: last '1' already consumed - send remaining '01'
    send_bit(0); send_bit(1);
    if (match === 1) begin
      $display("[PASS] T3b: Overlapping second match detected");
      pass = pass + 1;
    end else begin
      $display("[FAIL] T3b: Expected overlapping match=1, got %b", match);
      fail = fail + 1;
    end
    din = 0;
    @(posedge clk); #1;
    @(posedge clk); #1;

    // ?? T4: 1101 ? match fires on last 101 ??????????????????????????????
    do_reset;
    send_bit(1); send_bit(1); send_bit(0); send_bit(1);
    if (match === 1) begin
      $display("[PASS] T4: 1101 correctly detects match on last 101");
      pass = pass + 1;
    end else begin
      $display("[FAIL] T4: Expected match=1 after 1101, got %b", match);
      fail = fail + 1;
    end
    din = 0;
    @(posedge clk); #1;

    // ?? T5: Async reset mid-sequence clears output ???????????????????????
    do_reset;
    send_bit(1); send_bit(0); // halfway through 101
    reset = 1; #1;            // async - check immediately
    if (match === 0) begin
      $display("[PASS] T5: Async reset clears match");
      pass = pass + 1;
    end else begin
      $display("[FAIL] T5: match should be 0 on reset, got %b", match);
      fail = fail + 1;
    end
    reset = 0; din = 0;
    @(posedge clk); #1;
    @(posedge clk); #1;

    
// ?? T6: All zeros ? no match ever ????????????????????????????????????
    do_reset;
    send_bit(0); send_bit(0); send_bit(0); send_bit(0);
    if (match === 0) begin
      $display("[PASS] T6: All zeros gives no match");
      pass = pass + 1;
    end else begin
      $display("[FAIL] T6: Expected match=0 on all zeros, got %b", match);
      fail = fail + 1;
    end

    $display("\n%0d/%0d tests passed.", pass, pass + fail);
    $finish;
  end
endmodule

//-----------------------------------------------------------------------------
//
// Title       : seq_det_101
// Design      : seq_det_101
// Author      : DSPL
// Company     : DRDO
//
//-----------------------------------------------------------------------------
//
// File        : c:/My_Designs/Sequence_Detecto/seq_det_101/src/seq_det_101.v
// Generated   : Mon May 18 10:43:22 2026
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
//{module {seq_det_101}}

module seq_det_101 (
  input  wire clk,
  input  wire reset,
  input  wire din,
  output wire match
);

  // FSM states
  localparam S0 = 2'd0; // IDLE
  localparam S1 = 2'd1; // GOT 1
  localparam S2 = 2'd2; // GOT 10
  localparam S3 = 2'd3; // MATCH (101 seen)

  reg [1:0] state_q, state_next;
  reg       match_q, match_next;

  // ?? Sequential ????????????????????????????????????????????????????????
  always @(posedge clk or posedge reset) begin
    if (reset) begin
      state_q <= S0;
      match_q <= 1'b0;
    end else begin
      state_q <= state_next;
      match_q <= match_next;
    end
  end

  // ?? Combinational next-state ??????????????????????????????????????????
  always @(*) begin
    state_next = state_q;
    match_next = 1'b0;

    case (state_q)
      S0: state_next = din ? S1 : S0;
      S1: state_next = din ? S1 : S2;       // double 1 ? stay in S1
      S2: begin
        if (din) begin
          state_next = S3;
          match_next = 1'b1;                 // pattern complete!
        end else
          state_next = S0;
      end
      S3: state_next = din ? S1 : S2;       // overlapping: last '1' seeds next
    endcase
  end

  assign match = match_q;

endmodule


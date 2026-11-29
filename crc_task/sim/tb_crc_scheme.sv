`timescale 1ns / 1ns

module TbCrcScheme;
  parameter ITERATIONS = 100;
  parameter MAX_LENGTH = 1024;

  // x^23 + x^5 + 1 polynomial
  function logic [22:0] crc23Func(input [22:0] state, input data);
    logic [22:0] result;
    logic feedback;

    feedback = state[22] ^ data;
    result = {state[21:0], 1'b0};
    result[0] = result[0] ^ feedback;
    result[5] = result[5] ^ feedback;

    return result;
  endfunction

  logic rst = 0;
  logic clk = 0;
  logic data = 0;
  logic [22:0] crc, refCrc;

  int   length;
  logic currentBit;

  initial begin
    $dumpfile("work/wave.ocd");
    $dumpvars(0, TbCrcScheme);
  end

  initial begin
    for (int i = 0; i < ITERATIONS; i++) begin
      @(negedge clk);
      rst = 1'b1;
      @(posedge clk);
      #1;
      assert (crc == 23'b0)
      else $error("CRC register was not reset");

      @(negedge clk);
      rst = 1'b0;
      refCrc = 23'b0;

      length = $urandom_range(1, MAX_LENGTH);
      for (int j = 0; j < length; j++) begin
        currentBit = $urandom_range(0, 1);
        refCrc = crc23Func(refCrc, currentBit);
        data = currentBit;

        @(posedge clk);
        #1;
        assert (crc == refCrc)
        else $error("CRC23 calculation failed: rtl - %b, model - %b", crc, refCrc);
        @(negedge clk);
      end

    end

    $finish;
  end

  always #5 clk = ~clk;

  CrcScheme CrcSchemeInstance (
      .clk_ (clk),
      .rst_ (rst),
      .data_(data),
      .crc_ (crc)
  );

endmodule

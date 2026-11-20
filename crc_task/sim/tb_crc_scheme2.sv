`timescale 1ns / 1ns

module tb_crc_scheme2;
  localparam integer MESSAGE_BITS = 32;
  localparam logic [23:0] POLYNOMIAL = 24'b100000000000000000100001;

  logic        clk_ = 1'b0;
  logic        rst_ = 1'b0;
  logic        valid_ = 1'b0;
  logic        data_ = 1'b0;
  logic [22:0] crc_;

  crc_scheme2 dut (
      .clk_(clk_),
      .rst_(rst_),
      .data_(data_),
      .valid_(valid_),
      .crc_(crc_)
  );

  always #5 clk_ = ~clk_;

  function automatic [22:0] crcScheme1(input logic [31:0] message_);
    logic [54:0] dividend_;
    begin
      dividend_ = {message_, 23'b0};
      for (int i = 54; i >= 23; i--) begin
        if (dividend_[i]) begin
          dividend_[i -: 24] = dividend_[i -: 24] ^ POLYNOMIAL;
        end
      end
      crcScheme1 = dividend_[22:0];
    end
  endfunction

  task resetDut;
    begin
      @(negedge clk_);
      rst_ = 1'b1;
      valid_ = 1'b0;
      @(posedge clk_);
      #1;
      assert (crc_ == 23'b0)
        else $error("CRC register was not reset");
      rst_ = 1'b0;
    end
  endtask

  task checkMessage(input logic [31:0] message_);
    logic [22:0] expectedCrc_;
    begin
      expectedCrc_ = crcScheme1(message_);
      resetDut();
      for (int i = MESSAGE_BITS - 1; i >= 0; i--) begin
        @(negedge clk_);
        data_ = message_[i];
        valid_ = 1'b1;
        @(posedge clk_);
      end
      @(negedge clk_);
      valid_ = 1'b0;
      #1;
      assert (crc_ == expectedCrc_)
        else $error(
            "Wrong CRC for message %h: expected %h, got %h",
            message_,
            expectedCrc_,
            crc_
        );
      $display("Message %h: CRC = %h", message_, crc_);
    end
  endtask

  initial begin
    $dumpfile("work/wave.ocd");
    $dumpvars(0, tb_crc_scheme2);

    checkMessage(32'h00000000);
    checkMessage(32'hFFFFFFFF);
    checkMessage(32'h12345678);
    checkMessage(32'hA5A5A5A5);
    checkMessage(32'hDEADBEEF);
    for (int message = 0; message < 256; message++) begin
      checkMessage({24'b0, message[7:0]});
    end

    $display("All CRC tests passed.");
    $finish;
  end

endmodule

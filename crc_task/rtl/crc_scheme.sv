
/// @file crc_scheme.sv
/// @brief Последовательная схема CRC для полинома x^23 + x^5 + 1.
///

/// @param[in] clk_ Тактовый сигнал.
/// @param[in] rst_ Синхронный сброс регистра CRC.
/// @param[in] data_ Очередной входной бит сообщения.
/// @param[out] crc_ Текущее значение контрольной суммы CRC.
module CrcScheme (
    input  logic        clk_,
    input  logic        rst_,
    input  logic        data_,
    output logic [22:0] crc_
);

  logic mainXor;

  assign mainXor = data_ ^ crc_[22];

  always @(posedge clk_) begin
    if (rst_) begin
      crc_ <= 23'b0;
    end else begin
      for (int i = 0; i < 23; i++) begin
        if (i == 0) crc_[i] <= mainXor;
        else if (i == 5) crc_[i] <= mainXor ^ crc_[i-1];
        else crc_[i] <= crc_[i-1];
      end
    end
  end

endmodule

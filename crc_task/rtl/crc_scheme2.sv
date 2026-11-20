/// @file crc_scheme2.sv
/// @brief Последовательная схема CRC-23 для полинома x^23 + x^5 + 1.
///

/// @param[in] clk_ Тактовый сигнал.
/// @param[in] rst_ Синхронный сброс регистра CRC.
/// @param[in] data_ Очередной входной бит сообщения.
/// @param[in] valid_ Разрешение обработки входного бита.
/// @param[out] crc_ Текущее значение контрольной суммы CRC.
module crc_scheme2 (
    input  logic        clk_,
    input  logic        rst_,
    input  logic        data_,
    input  logic        valid_,
    output logic [22:0] crc_
);

  localparam logic [22:0] POLYNOMIAL = 23'b00000000000000000100001;
  logic feedback_;

  always @(*) begin
    feedback_ = crc_[22] ^ data_;
  end

  always @(posedge clk_) begin
    if (rst_) begin
      crc_ <= 23'b0;
    end else if (valid_) begin
      crc_ <= {crc_[21:0], 1'b0} ^
              ({23{feedback_}} & POLYNOMIAL);
    end
  end

endmodule

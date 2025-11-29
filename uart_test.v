module uart_test(
    input wire clk,              // 50MHz板载时钟
    output reg uart_tx           // UART发送，PIN_F14
);

// ========================================
// 测试数据生成（0x00 → 0xFF循环，20次/秒）
// ========================================
parameter CLK_FREQ = 50_000_000;
parameter SEND_RATE = 20;  // 每秒20个字节
parameter SEND_PERIOD = CLK_FREQ / SEND_RATE;  // 2,500,000时钟周期

reg [21:0] send_counter;
reg [7:0] test_data;
reg data_ready;

always @(posedge clk) begin
    send_counter <= send_counter + 1;
    
    if (send_counter == SEND_PERIOD - 1) begin
        send_counter <= 0;
        test_data <= test_data + 1;  // 自动从0x00到0xFF循环
        data_ready <= 1;
    end else begin
        data_ready <= 0;
    end
end

// ========================================
// UART发送模块（115200 bps）
// ========================================
parameter BAUD_RATE = 115200;
parameter BIT_PERIOD = CLK_FREQ / BAUD_RATE;  // 434时钟周期/位

reg [15:0] uart_timer;
reg [3:0] bit_index;
reg [7:0] tx_byte;
reg tx_busy;

always @(posedge clk) begin
    if (!tx_busy && data_ready) begin
        // 开始发送新数据
        tx_byte <= test_data;
        tx_busy <= 1;
        bit_index <= 0;
        uart_timer <= 0;
        uart_tx <= 0;  // Start bit (低电平)
    end else if (tx_busy) begin
        if (uart_timer == BIT_PERIOD - 1) begin
            uart_timer <= 0;
            
            if (bit_index < 8) begin
                // 发送数据位（LSB first）
                uart_tx <= tx_byte[bit_index];
                bit_index <= bit_index + 1;
            end else if (bit_index == 8) begin
                // 发送Stop bit（高电平）
                uart_tx <= 1;
                bit_index <= bit_index + 1;
            end else begin
                // 发送完成
                tx_busy <= 0;
                uart_tx <= 1;  // 空闲状态为高电平
            end
        end else begin
            uart_timer <= uart_timer + 1;
        end
    end else begin
        uart_tx <= 1;  // 空闲状态
    end
end

endmodule


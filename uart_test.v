module uart_test(
    input wire clk,              // 50MHz板载时钟
    output reg uart_tx,          // UART发送，PIN_F10
    output reg led               // LED指示，每发送一次翻转
);

// ========================================
// 测试数据生成（0x00 → 0xFF循环，20次/秒）
// ========================================
parameter CLK_FREQ = 50_000_000;
parameter SEND_RATE = 20;  // 每秒20个字节
parameter SEND_PERIOD = CLK_FREQ / SEND_RATE;  // 2,500,000时钟周期 = 50ms

reg [25:0] send_counter;  // 26位足够容纳50,000,000
reg [7:0] test_data;
reg send_trigger;

// 初始化
initial begin
    send_counter = 0;
    test_data = 0;
    send_trigger = 0;
end

always @(posedge clk) begin
    send_counter <= send_counter + 1;
    
    if (send_counter == SEND_PERIOD - 1) begin
        send_counter <= 0;
        send_trigger <= 1;  // 触发发送
    end else begin
        send_trigger <= 0;
    end
end

// ========================================
// UART发送模块（19200 bps, N-8-1）
// ========================================
parameter BAUD_RATE = 19200;
parameter BIT_PERIOD = CLK_FREQ / BAUD_RATE;  // 2604时钟周期/位

reg [15:0] uart_timer;
reg [3:0] bit_index;
reg [7:0] tx_byte;
reg tx_busy;

// 初始化UART和LED
initial begin
    uart_timer = 0;
    bit_index = 0;
    tx_byte = 0;
    tx_busy = 0;
    uart_tx = 1;  // 空闲状态
    led = 0;      // LED初始熄灭
end

always @(posedge clk) begin
    // 等待发送触发，且上一次发送已完成
    if (send_trigger && !tx_busy) begin
        tx_byte <= test_data;
        test_data <= test_data + 1;  // 数据递增
        tx_busy <= 1;
        bit_index <= 0;
        uart_timer <= 0;
        uart_tx <= 0;  // Start bit (低电平)
        led <= ~led;   // LED翻转，指示发送
    end 
    // 正在发送数据
    else if (tx_busy) begin
        if (uart_timer == BIT_PERIOD - 1) begin
            uart_timer <= 0;
            
            if (bit_index < 8) begin
                // 发送8个数据位（LSB first）
                uart_tx <= tx_byte[bit_index];
                bit_index <= bit_index + 1;
            end else if (bit_index == 8) begin
                // 发送Stop bit（高电平）
                uart_tx <= 1;
                bit_index <= bit_index + 1;
            end else begin
                // 发送完成，回到空闲状态
                tx_busy <= 0;
                uart_tx <= 1;
            end
        end else begin
            uart_timer <= uart_timer + 1;
        end
    end 
    // 空闲状态
    else begin
        uart_tx <= 1;
    end
end

endmodule


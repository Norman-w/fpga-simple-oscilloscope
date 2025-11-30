module uart_test(
    input wire clk,              // 50MHz板载时钟
    output reg uart_tx,          // UART发送，PIN_F10
    output reg led               // LED指示，每发送一次翻转
);

// ========================================
// 测试数据生成（0.5Hz正弦波，20次/秒采样）
// ========================================
parameter CLK_FREQ = 50_000_000;
parameter SEND_RATE = 20;  // 每秒20个字节
parameter SEND_PERIOD = CLK_FREQ / SEND_RATE;  // 2,500,000时钟周期 = 50ms

// 0.5Hz正弦波：周期2秒，20点/秒 = 40点/周期
parameter SINE_POINTS = 40;

reg [25:0] send_counter;  // 26位足够容纳50,000,000
reg [5:0] sine_index;     // 6位够表示0-39
reg send_trigger;

// 40点正弦波查找表 (0.5Hz, 一个周期40个点)
reg [7:0] sine_lut [0:39];

// 初始化正弦表
initial begin
    send_counter = 0;
    sine_index = 0;
    send_trigger = 0;
    
    // 生成40点正弦波 (0-255范围)
    sine_lut[0]  = 128; sine_lut[1]  = 148; sine_lut[2]  = 168; sine_lut[3]  = 187;
    sine_lut[4]  = 205; sine_lut[5]  = 221; sine_lut[6]  = 234; sine_lut[7]  = 244;
    sine_lut[8]  = 251; sine_lut[9]  = 254; sine_lut[10] = 255; sine_lut[11] = 251;
    sine_lut[12] = 244; sine_lut[13] = 234; sine_lut[14] = 221; sine_lut[15] = 205;
    sine_lut[16] = 187; sine_lut[17] = 168; sine_lut[18] = 148; sine_lut[19] = 128;
    sine_lut[20] = 107; sine_lut[21] = 87;  sine_lut[22] = 68;  sine_lut[23] = 50;
    sine_lut[24] = 34;  sine_lut[25] = 21;  sine_lut[26] = 11;  sine_lut[27] = 4;
    sine_lut[28] = 1;   sine_lut[29] = 0;   sine_lut[30] = 4;   sine_lut[31] = 11;
    sine_lut[32] = 21;  sine_lut[33] = 34;  sine_lut[34] = 50;  sine_lut[35] = 68;
    sine_lut[36] = 87;  sine_lut[37] = 107; sine_lut[38] = 128; sine_lut[39] = 128;
end

always @(posedge clk) begin
    send_counter <= send_counter + 1;
    
    if (send_counter == SEND_PERIOD - 1) begin
        send_counter <= 0;
        send_trigger <= 1;  // 触发发送
        
        // 正弦波索引递增（0-39循环）
        if (sine_index == SINE_POINTS - 1)
            sine_index <= 0;
        else
            sine_index <= sine_index + 1;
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
        tx_byte <= sine_lut[sine_index];  // 从正弦表读取数据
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


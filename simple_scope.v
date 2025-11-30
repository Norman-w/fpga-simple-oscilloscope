module simple_scope(
    // 系统时钟
    input wire clk,              // 50MHz板载时钟
    
    // ADC通道A接口
    output wire adc_ack,         // 给AD9226的采样时钟（ACK）
    input wire [11:0] adc_a,     // AD9226通道A数据（A1-A12）
    output wire adc_ora,         // 通道A输出使能（ORA）
    
    // 串口输出（到ESP32或PC）
    output reg uart_tx,          // UART发送，20 SPS，8位数据
    
    // 板载LED指示（发送闪烁）
    output reg led               // LED在每次发送时翻转
);

// ========================================
// 1. ADC控制
// ========================================
assign adc_ack = clk;       // 50MHz采样时钟
assign adc_ora = 1'b1;      // 始终使能输出

// ========================================
// 2. 数据采样与降采样（50M → 20 SPS）
// ========================================
parameter DECIMATION_RATIO = 2_500_000;  // 50M / 20 = 2.5M

reg [21:0] decimation_counter;
reg [7:0] output_sample;
reg sample_ready;

// 初始化
initial begin
    decimation_counter = 0;
    output_sample = 0;
    sample_ready = 0;
end

always @(posedge clk) begin
    decimation_counter <= decimation_counter + 1;
    
    if (decimation_counter == DECIMATION_RATIO - 1) begin
        decimation_counter <= 0;
        output_sample <= adc_a[11:4];  // 12bit → 8bit
        sample_ready <= 1;
    end else begin
        sample_ready <= 0;
    end
end

// ========================================
// 3. UART发送模块（19200 bps）
// ========================================
parameter CLK_FREQ = 50_000_000;
parameter BAUD_RATE = 19200;
parameter BIT_PERIOD = CLK_FREQ / BAUD_RATE;  // 2604时钟周期/位

reg [15:0] uart_timer;
reg [3:0] bit_index;
reg [7:0] tx_byte;
reg tx_busy;

// 初始化
initial begin
    uart_tx = 1;
    tx_busy = 0;
    bit_index = 0;
    uart_timer = 0;
    led = 0;
end

always @(posedge clk) begin
    if (!tx_busy && sample_ready) begin
        tx_byte <= output_sample;
        tx_busy <= 1;
        bit_index <= 0;
        uart_timer <= 0;
        uart_tx <= 0;  // Start bit
        led <= ~led;   // LED翻转，指示发送
    end else if (tx_busy) begin
        if (uart_timer == BIT_PERIOD - 1) begin
            uart_timer <= 0;
            
            if (bit_index < 8) begin
                uart_tx <= tx_byte[bit_index];
                bit_index <= bit_index + 1;
            end else if (bit_index == 8) begin
                uart_tx <= 1;  // Stop bit
                bit_index <= bit_index + 1;
            end else begin
                tx_busy <= 0;
                uart_tx <= 1;
            end
        end else begin
            uart_timer <= uart_timer + 1;
        end
    end else begin
        uart_tx <= 1;
    end
end

endmodule


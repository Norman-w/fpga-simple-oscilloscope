module simple_scope(
    // 系统时钟
    input wire clk,              // 50MHz板载时钟
    
    // ADC通道A接口
    output wire adc_ack,         // 给AD9226的采样时钟（ACK）
    input wire [11:0] adc_a,     // AD9226通道A数据（A1-A12）
    output wire adc_ora,         // 通道A输出使能（ORA）
    
    // 串口（CH340）
    output reg uart_tx,          // 发送到CH340
    
    // 板载LED指示（采样值）
    output wire led,             // LED指示采样值最高位
    
    // 测试波形输出
    output wire dac_out          // DAC输出（接回ADC输入）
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
// 3. UART发送模块（115200 bps）
// ========================================
parameter CLK_FREQ = 50_000_000;
parameter BAUD_RATE = 115200;
parameter BIT_PERIOD = CLK_FREQ / BAUD_RATE;

reg [15:0] uart_timer;
reg [3:0] bit_index;
reg [7:0] tx_byte;
reg tx_busy;

always @(posedge clk) begin
    if (!tx_busy && sample_ready) begin
        tx_byte <= output_sample;
        tx_busy <= 1;
        bit_index <= 0;
        uart_timer <= 0;
        uart_tx <= 0;  // Start bit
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

// ========================================
// 4. LED指示（PWM，由采样值控制亮度）
// ========================================
parameter PWM_PERIOD = 50_000;  // 1kHz PWM
reg [15:0] pwm_counter;
reg [15:0] pwm_threshold;

always @(posedge clk) begin
    pwm_counter <= pwm_counter + 1;
    if (pwm_counter >= PWM_PERIOD - 1) begin
        pwm_counter <= 0;
    end
    
    pwm_threshold <= output_sample * 196;  // 0-255 → 0-50000
end

assign led = (pwm_counter < pwm_threshold) ? 1'b1 : 1'b0;

// ========================================
// 5. DAC波形输出（2Hz正弦波）
// ========================================
reg [7:0] sine_index;
reg [16:0] sine_phase_acc;
parameter SINE_PHASE_INC = 381;  // 调整得到2Hz

// 简化的正弦表（256点）
reg [7:0] sine_value;
always @(*) begin
    case (sine_index[7:6])
        2'b00: sine_value = 128 + (sine_index[5:0] << 1);        // 0-90度
        2'b01: sine_value = 255 - (sine_index[5:0] << 1);        // 90-180度
        2'b10: sine_value = 128 - (sine_index[5:0] << 1);        // 180-270度
        2'b11: sine_value = (sine_index[5:0] << 1);              // 270-360度
    endcase
end

always @(posedge clk) begin
    sine_phase_acc <= sine_phase_acc + SINE_PHASE_INC;
    if (sine_phase_acc >= 97656) begin
        sine_phase_acc <= sine_phase_acc - 97656;
        sine_index <= sine_index + 1;
    end
end

// DAC PWM输出
reg [15:0] dac_pwm_counter;
reg [15:0] dac_pwm_threshold;

always @(posedge clk) begin
    dac_pwm_counter <= dac_pwm_counter + 1;
    if (dac_pwm_counter >= PWM_PERIOD - 1) begin
        dac_pwm_counter <= 0;
    end
    
    dac_pwm_threshold <= sine_value * 196;
end

assign dac_out = (dac_pwm_counter < dac_pwm_threshold) ? 1'b1 : 1'b0;

endmodule


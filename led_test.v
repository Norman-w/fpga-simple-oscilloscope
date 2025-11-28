module led_test(
    input wire clk,           // 时钟输入，50MHz
    output reg test_pin       // 测试引脚输出
);

// SOS摩尔斯电码信号
// S = · · · (三个短信号)
// O = — — — (三个长信号)
// S = · · · (三个短信号)

parameter CLK_FREQ = 50_000_000;           // 50MHz时钟
parameter UNIT_TIME_MS = 200;               // 基本单位时间200ms
parameter UNIT_COUNT = CLK_FREQ / 1000 * UNIT_TIME_MS - 1;  // 10,000,000 - 1

// SOS时序定义（单位：基本时间单位）
// 短信号: 1单位亮
// 长信号: 3单位亮
// 信号间隔: 1单位灭
// 字母间隔: 3单位灭
// 单词间隔: 7单位灭

reg [27:0] counter;   // 计数器
reg [5:0] step;       // 步骤计数器（0-31）

// SOS完整序列（每一步的持续时间和状态）
// step 0-5: S (· · ·)
// step 6-8: 字母间隔
// step 9-14: O (— — —)
// step 15-17: 字母间隔
// step 18-23: S (· · ·)
// step 24-30: 单词间隔

always @(posedge clk) begin
    if (counter >= UNIT_COUNT) begin
        counter <= 28'd0;
        
        // 步骤控制
        case (step)
            // S: 第一个点
            6'd0: begin test_pin <= 1'b0; step <= step + 1; end  // 亮
            6'd1: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            // S: 第二个点
            6'd2: begin test_pin <= 1'b0; step <= step + 1; end  // 亮
            6'd3: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            // S: 第三个点
            6'd4: begin test_pin <= 1'b0; step <= step + 1; end  // 亮
            6'd5: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            
            // 字母间隔（额外2个单位，因为已经有1个单位了）
            6'd6: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            6'd7: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            
            // O: 第一个划（需要3个单位）
            6'd8: begin test_pin <= 1'b0; step <= step + 1; end   // 亮1
            6'd9: begin test_pin <= 1'b0; step <= step + 1; end   // 亮2
            6'd10: begin test_pin <= 1'b0; step <= step + 1; end  // 亮3
            6'd11: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            // O: 第二个划
            6'd12: begin test_pin <= 1'b0; step <= step + 1; end  // 亮1
            6'd13: begin test_pin <= 1'b0; step <= step + 1; end  // 亮2
            6'd14: begin test_pin <= 1'b0; step <= step + 1; end  // 亮3
            6'd15: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            // O: 第三个划
            6'd16: begin test_pin <= 1'b0; step <= step + 1; end  // 亮1
            6'd17: begin test_pin <= 1'b0; step <= step + 1; end  // 亮2
            6'd18: begin test_pin <= 1'b0; step <= step + 1; end  // 亮3
            6'd19: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            
            // 字母间隔
            6'd20: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            6'd21: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            
            // S: 第一个点
            6'd22: begin test_pin <= 1'b0; step <= step + 1; end  // 亮
            6'd23: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            // S: 第二个点
            6'd24: begin test_pin <= 1'b0; step <= step + 1; end  // 亮
            6'd25: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            // S: 第三个点
            6'd26: begin test_pin <= 1'b0; step <= step + 1; end  // 亮
            6'd27: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            
            // 单词间隔（6个单位，因为已经有1个了）
            6'd28: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            6'd29: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            6'd30: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            6'd31: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            6'd32: begin test_pin <= 1'b1; step <= step + 1; end  // 灭
            6'd33: begin test_pin <= 1'b1; step <= 6'd0; end      // 灭，重新开始
            
            default: step <= 6'd0;
        endcase
    end else begin
        counter <= counter + 1'b1;
    end
end

endmodule

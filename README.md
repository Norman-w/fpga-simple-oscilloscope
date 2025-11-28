# EP4CE10F17C8 FPGA LED控制项目

## 项目概述

EP4CE10F17C8开发板LED控制程序，实现SOS摩尔斯电码信号输出。

- **芯片**: Cyclone IV E EP4CE10F17C8
- **配置Flash**: EPCS16
- **功能**: LED输出SOS信号（· · · — — — · · ·）
- **工具**: Quartus Prime 18.1

---

## 快速使用

### 编译
```bash
compile_test.bat
```

### 下载到FPGA（临时，断电丢失）
```bash
download_test.bat
```

### 固化到Flash（永久，断电保持）
```bash
# 1. 生成.jic文件
D:\WindowsOnly\Software\Quartus-lite-18.1\quartus\bin64\quartus_cpf -c led_test.cof

# 2. 烧录到Flash
D:\WindowsOnly\Software\Quartus-lite-18.1\quartus\bin64\quartus_pgm -c USB-Blaster -m JTAG -o "IPV;led_test.jic"
```

---

## 工作原理

### FPGA配置两种模式

| 模式 | 文件格式 | 存储位置 | 断电保持 | 下载时间 | 用途 |
|------|---------|---------|---------|---------|------|
| **SRAM配置** | .sof | FPGA内部SRAM | ❌ | ~2秒 | 开发调试 |
| **Flash固化** | .jic | 外部EPCS16 | ✅ | ~13秒 | 产品化 |

### 代码逻辑

**时钟分频**：50MHz → 200ms基本时间单位

**SOS时序**：
- S: 3个短信号（200ms亮 + 200ms灭）× 3
- O: 3个长信号（600ms亮 + 200ms灭）× 3
- 字母间隔：600ms
- 循环间隔：1400ms

**引脚配置**：
- `clk`: PIN_E1 (50MHz时钟输入)
- `test_pin`: PIN_L3 (LED输出)

---

## 项目结构

```
test-led-by-cursor/
├── led_test.v              # Verilog源代码（SOS信号逻辑）
├── led_test.qpf            # Quartus项目文件
├── led_test.qsf            # Quartus设置文件（器件型号、引脚分配）
├── led_test.jic            # Flash配置文件（固化用）
├── compile_test.bat        # 编译脚本
├── download_test.bat       # 下载脚本（.sof到FPGA）
├── quartus_path.txt        # Quartus安装路径配置
│
├── output_files/           # 编译输出目录
│   ├── led_test.sof        # FPGA配置文件（SRAM临时）
│   ├── led_test.fit.rpt    # 布局布线报告
│   ├── led_test.map.rpt    # 综合报告
│   ├── led_test.sta.rpt    # 时序分析报告
│   └── ...                 # 其他编译报告
│
├── db/                     # 编译数据库（中间文件）
└── incremental_db/         # 增量编译数据（加速重新编译）
```

---

## 文件详解

### 源代码文件

- **led_test.v**: Verilog HDL源代码
  - 模块：`led_test`
  - 输入：`clk` (50MHz时钟)
  - 输出：`test_pin` (LED控制)
  - 参数：`CLK_FREQ=50_000_000`, `UNIT_TIME_MS=200`

### 项目配置文件

- **led_test.qpf**: Quartus项目文件
  - 定义项目名称和版本

- **led_test.qsf**: Quartus设置文件
  - 器件型号：`EP4CE10F17C8`
  - 引脚分配：
    - `PIN_E1` → clk
    - `PIN_L3` → test_pin
  - IO标准：3.3-V LVTTL
  - 编译选项

### 编译输出文件

- **led_test.sof**: SRAM Object File
  - 用途：临时下载到FPGA
  - 特点：快速，断电丢失
  - 大小：~350KB

- **led_test.jic**: JTAG Indirect Configuration File
  - 用途：烧录到Flash（EPCS16）
  - 特点：慢速，断电保持
  - 大小：~2MB
  - 包含：Flash Loader + SOF数据

### 脚本文件

- **compile_test.bat**: 
  - 自动读取`quartus_path.txt`
  - 清理旧编译文件
  - 调用`quartus_sh --flow compile`
  - 显示编译结果

- **download_test.bat**:
  - 检查.sof文件存在
  - 调用`quartus_pgm`下载到FPGA
  - JTAG模式，USB-Blaster接口

### 配置文件

- **quartus_path.txt**: 
  ```
  D:\WindowsOnly\Software\Quartus-lite-18.1\quartus\bin64
  ```
  存储Quartus安装路径，脚本自动读取

---

## 关键命令

### 编译
```bash
quartus_sh --flow compile led_test
```

### 下载到FPGA (SRAM)
```bash
quartus_pgm -c USB-Blaster -m JTAG -o "p;output_files/led_test.sof"
```

### 生成Flash配置文件
```bash
quartus_cpf -c led_test.cof
```
需要先创建`.cof`配置文件，指定：
- EPROM名称：EPCS16
- Flash Loader设备：EP4CE10
- SOF文件路径

### 烧录到Flash (固化)
```bash
quartus_pgm -c USB-Blaster -m JTAG -o "IPV;led_test.jic"
```
- `IPV`: Indirect Program/Verify模式
- 通过FPGA间接编程Flash
- 包含擦除、烧录、验证三个步骤

---

## 重要注意事项

### 芯片型号

- ❌ 错误：`EP4CE10F17C8N`（末尾带N）
- ✅ 正确：`EP4CE10F17C8`

Quartus 18.1不识别带N后缀的型号。

### 引脚分配

当前配置：
- 时钟：`PIN_E1`（需根据实际开发板确认）
- LED：`PIN_L3`（测试引脚）

**修改方法**：编辑`led_test.qsf`中的`set_location_assignment`

### Flash芯片

本项目使用：**EPCS16** (16Mbit串行Flash)

其他可能型号：EPCS4, EPCS64, EPCQ16等

查找方法：
1. 查看开发板原理图
2. 观察FPGA旁边的8脚芯片

### LED极性

代码假设：**低电平点亮**（`test_pin <= 1'b0`为亮）

如果LED不亮或逻辑相反：
- 修改`led_test.v`中的输出极性
- 将`test_pin <= 1'b0`改为`test_pin <= 1'b1`

---

## 开发流程

```
编写代码 (led_test.v)
    ↓
配置项目 (led_test.qsf)
    ↓
编译 (compile_test.bat)
    ↓ 生成 .sof
    ↓
下载测试 (download_test.bat)
    ↓ 验证功能
    ↓
生成 .jic (quartus_cpf)
    ↓
烧录Flash (quartus_pgm IPV模式)
    ↓
断电测试 ✓ 固化成功
```

---

## 验证方法

### SRAM模式验证
1. 运行`download_test.bat`
2. 立即观察LED
3. 应看到SOS信号

### Flash固化验证
1. 烧录.jic到Flash
2. 断开USB和下载器
3. 开发板断电
4. 重新上电（仅供电）
5. **LED自动显示SOS信号** ✓

---

## 故障排除

### 编译失败
- 检查芯片型号（不带N后缀）
- 确认Quartus路径正确（`quartus_path.txt`）
- 查看编译报告：`output_files/led_test.fit.rpt`

### 时钟引脚问题（重要！）
**针对EP4CE6E22C8开发板：**
- 不同厂商的开发板时钟引脚可能不同
- 常见时钟引脚：
  - PIN_23 (CLK1)
  - PIN_91 (CLK4) ✓ 当前使用
  - PIN_24 (CLK2)
  - PIN_25 (CLK3)
- **症状**：LED不闪烁或无变化
- **解决方法**：
  1. 查看开发板原理图确认时钟引脚
  2. 或使用示波器测试上述引脚，找到稳定方波信号（50MHz或25MHz）
  3. 修改`led_test.qsf`中的`set_location_assignment PIN_XX -to clk`
  4. 重新编译并下载测试

### 下载失败
- 确认USB-Blaster驱动已安装
- 检查USB连接和开发板供电
- 运行：`quartus_pgm -l` 检测硬件

### LED不亮
- 检查引脚分配（`PIN_E1`时钟，`PIN_L3`输出）
- 尝试反转LED极性
- 确认外置LED连接：GND + L3 + 限流电阻

### Flash固化后不工作
- 检查开发板配置模式（应为AS模式，非JTAG）
- 确认.jic文件生成正确
- 重新烧录Flash

---

## 技术参数

- **FPGA**: Cyclone IV E EP4CE10F17C8
- **封装**: FBGA256
- **逻辑单元**: 10,320 LEs
- **存储器**: 423 Kbits
- **时钟**: 50MHz晶振
- **Flash**: EPCS16 (16Mbit)
- **IO标准**: 3.3V LVTTL
- **使用资源**: 52 LCs, 1 输入, 1 输出

---

## 版本历史

- **v1.0** - SOS信号基础版本
  - 实现摩尔斯电码SOS输出
  - 支持SRAM临时下载
  - 支持Flash固化
  - 基本时间单位：200ms

---

## 许可

本项目仅供Norman后续的FPGA学习和参考使用。


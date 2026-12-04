# cpu-design

> CPU 设计实验：PLCPU 与 SCCPU 的 Verilog 实现及 FPGA 工程。

## 课程信息

- 课程：计算机组成原理 / CPU 设计
- 学期：待补充
- 原始目录：`D:\CPU-design`

## 内容

| 目录 | 说明 |
|---|---|
| `code/plcpu_fpga/PLCPU/` | PLCPU Vivado 工程（流水线 CPU） |
| `code/sccpu_fpga/SCCPU/` | SCCPU Vivado 工程（单周期 CPU） |
| `test/` | 测试程序与测试用例 |

## 技术栈

Verilog · Xilinx Vivado

## 打开方式

使用 Vivado 打开各工程目录下的 `.xpr` 文件；综合、实现与仿真生成的中间文件已通过 `.gitignore` 排除。

## 说明

Vivado 中间产物（`.cache`、`.runs`、`.ip_user_files` 等）体积大且可再生成，未纳入版本库。

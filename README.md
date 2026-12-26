# RV32I Single-Cycle CPU

基于 Verilog 实现的单周期 RISC-V（RV32I 子集）处理器。五级流水线演进版本位于同级目录 `../pipeline_learning/`。

## 当前状态

| 项目 | 状态 |
|---|---|
| 仿真测试 | `tb_top.v` 72 条指令测试程序，**31 项检查通过**（29 个寄存器 + 2 个 DMEM 字） |
| 已实现指令 | 约 30 条助记符：R 型 10 条、I(ALU) 9 条、`lw`/`sw`、B 型 6 条、`lui`、`jal`、`jalr` |
| 未实现指令 | `lb/lh/lbu/lhu/sb/sh/auipc` 及 M 扩展（8 条） |
| 存储模型 | `imem` 异步读（ROM）；`dmem` 同步写、异步读，当前按字访问 |

## 模块结构（14 个活跃模块）

| 文件 | 功能 |
|---|---|
| `top.v` | 单周期顶层，例化数据通路与控制单元（`lui` 指令强制 `rs1 = 0`） |
| `pc.v` / `reg32.v` | 程序计数器与通用 32 位寄存器 |
| `pc4.v` / `pcimm.v` | `PC + 4` 与分支 / `JAL` 目标地址计算 |
| `mux_PC.v` | 下一 PC 选择（`PC+4` / `PC+imm` / `ALUresult`） |
| `imem.v` | 指令存储器（内置 72 字测试程序） |
| `regfile.v` | 32×32 寄存器堆（上升沿写入，`x0` 恒为 0） |
| `controller.v` | 指令译码，输出 `PCsrc`、`Resultsrc`、`Immsrc`、`ALUcontrol` 等控制信号 |
| `imm.v` | I / S / B / U / J 立即数生成与符号扩展 |
| `alu32.v` | 32 位 ALU，输出 `result`、`zero`、`lt`、`ltu` |
| `mux_ALUsrc.v` | ALU B 操作数选择（寄存器 / 立即数） |
| `dmem.v` | 数据存储器（按字读写） |
| `mux_result.v` | 写回数据选择（ALU / DMEM / `PC+4`） |

## 核心控制编码

- `PCsrc[1:0]`：`00` = `PC+4` / `01` = `PC+imm` / `10` = `ALUresult`（`jalr`）
- `Resultsrc[1:0]`：`00` = ALU / `01` = DMEM / `10` = `PC+4`
- `Immsrc[2:0]`：`000` = R / `001` = I / `010` = S / `011` = B / `100` = U / `101` = J
- `ALUcontrol[3:0]`：`0` add / `1` sub / `2` and / `3` xor / `4` or / `5` sll / `6` srl / `7` sra / `8` slt / `9` sltu

## 仿真运行

依赖 Icarus Verilog（`iverilog`、`vvp` 需在 `PATH` 中）：

```powershell
New-Item -ItemType Directory -Force build | Out-Null
$rtl = Get-ChildItem *.v | Where-Object { $_.Name -notlike 'tb_*' }
iverilog -g2012 -s tb_top -o build/sim.out $rtl.FullName tb_top.v
vvp build/sim.out
```

- 整机测试：`tb_top.v`（固定等待 90 拍，31 项检查）
- 模块测试：`tb_ALU.v`、`tb_dmem.v`、`tb_imem.v`、`tb_imm.v`、`tb_pc.v`、`tb_reg32.v`、`tb_regfile.v`

仿真生成的 `.vcd` 波形文件与 `build/` 目录已加入 `.gitignore`。

## 待完善项

- 补充多程序回归、golden model 比对、`ecall` 停机与 `$fatal` 非零退出机制
- 补充字节/半字访存（`lb/lh/lbu/lhu/sb/sh`）、`auipc` 及 M 扩展

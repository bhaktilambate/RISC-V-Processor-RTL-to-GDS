# 32-bit RISC-V Processor
### SystemVerilog | RTL Design | Verification | RTL-to-GDSII | SKY130A

## Introduction

Designed and implemented a **32-bit single-cycle RISC-V processor** from RTL to physical layout using SystemVerilog and an open-source ASIC design flow.

The project explores processor microarchitecture, modular RTL development, functional verification, synthesis, timing analysis, and physical implementation targeting the **SkyWater SKY130A PDK**.

**The objective:** Bridge the gap between digital logic design and real-world ASIC implementation.

## Architecture

The processor consists of interconnected functional units forming a complete instruction execution datapath.

| Module | Function |
|---|---|
| Program Counter | Instruction sequencing and next-PC selection |
| Instruction Memory | Instruction fetch |
| Control Unit | Instruction decoding and control signal generation |
| Register File | 32 × 32-bit register architecture |
| Immediate Generator | I, S, B, U and J immediate generation |
| ALU | Arithmetic, logical, shift and comparison operations |
| Data Memory | Word-aligned load and store operations |

**Supported instruction operations:** R-type, I-type ALU operations, LW, SW, BEQ, BNE, BLT, BGE, BLTU, BGEU, JAL, JALR, LUI and AUIPC.

## 3D Chip Design

<!-- Replace this placeholder with your uploaded 3D chip design -->
<img width="1015" height="602" alt="image" src="https://github.com/user-attachments/assets/8b4e10c3-8b10-4915-8d2e-fd336eb1db91" />

## Tech Stack

| Domain | Tools |
|---|---|
| RTL Design | SystemVerilog |
| Simulation | Icarus Verilog, GTKWave |
| Static Analysis | Verilator |
| Logic Synthesis | Yosys |
| Physical Design | LibreLane, OpenROAD |
| DRC | Magic, KLayout |
| LVS | Netgen |
| Technology | SkyWater SKY130A |

## Verification

Functional verification and RTL analysis results:

- **19/19** integrated processor testbench checks passed.
- **11/11** ALU checks passed.
- **34/34** Control Unit checks passed.
- **10** Register File checks passed.
- **0 errors and 0 warnings** in final Verilator lint.

Physical verification:
- Magic DRC: 0 violations
- KLayout DRC: 0 violations
- Router DRC: 0 violations
- LVS: Match

## Physical Design Results

Successfully completed the configured RTL-to-GDSII implementation flow.

| Parameter | Result |
|---|---:|
| Target Clock Period | 10 ns |
| Target Frequency | 100 MHz |
| Core Area | 3,716.06 µm² |
| Die Area | 6,196.48 µm² |
| Cell Utilization | 75.9% |
| Standard Cells | 355 |
| Setup Slack | +5.416 ns |
| Hold Slack | +0.112 ns |
| Setup / Hold Violations | 0 / 0 |
| Estimated Total Power | 310.0 µW |


## Conclusion

Taking this processor from SystemVerilog RTL through verification, synthesis, physical design, and GDSII generation provided hands-on experience with the complete digital ASIC implementation lifecycle.Beyond building a functional processor, this project strengthened my understanding of microarchitecture, hardware verification, timing closure, physical constraints, and design trade-offs- the foundations of building efficient digital systems.

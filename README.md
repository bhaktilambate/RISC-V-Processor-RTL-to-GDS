# 32-bit RISC-V Processor | RTL-to-GDSII

## Introduction
A 32-bit single-cycle RISC-V processor designed in SystemVerilog and implemented through an end-to-end RTL-to-GDSII flow using open-source EDA tools and the SkyWater SKY130A PDK.

## Architecture
The processor integrates a Program Counter, Instruction Memory, Control Unit, Register File, Immediate Generator, ALU, Data Memory, and branch/jump control logic.

**Supported operations:** Arithmetic, logical, shift, LW/SW, conditional branches, JAL, JALR, LUI and AUIPC.

## 3D Chip Design
<img width="1015" height="602" alt="image" src="https://github.com/user-attachments/assets/52285139-346a-45d6-ac38-24023b65d64e" />

## Tech Stack
- **HDL:** SystemVerilog
- **Simulation:** Icarus Verilog, GTKWave
- **Linting:** Verilator
- **Synthesis & Physical Design:** Yosys, LibreLane, OpenROAD
- **Physical Verification:** Magic, KLayout, Netgen
- **PDK:** SkyWater SKY130A

## Verification
- Integrated testbench: **19/19 checks passed**
- Verilator lint: **0 errors, 0 warnings**
- DRC: **0 reported violations**
- LVS: **Match**

## Results

| Metric | Result |
|---|---:|
| Clock Target | 100 MHz |
| Core Area | 3,716.06 µm² |
| Utilization | 75.9% |
| Setup Slack | +5.416 ns |
| Hold Slack | +0.112 ns |
| Estimated Power | 310.0 µW |

---

**Disclaimer:** Educational implementation; physical-design results do not constitute foundry sign-off or fabrication approval.

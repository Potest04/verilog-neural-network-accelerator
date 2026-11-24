# Verilog Neural Network Accelerator

Digital Systems Hardware coursework for Aristotle University of Thessaloniki, 2025–26. The project implements a 32-bit ALU, a 16-bit accumulator calculator, a register file, and a small neural-network accelerator in Verilog.

| Files | Purpose |
| --- | --- |
| `alu.v` | Arithmetic, logic, and shift operations |
| `calc.v`, `calc_enc.v` | Calculator and button-to-opcode logic |
| `regfile.v` | Register file |
| `nn.v`, `mac_unit.v` | Neural-network accelerator and multiply-accumulate datapath |
| `calc_tb.v`, `tb_nn.v` | Calculator and accelerator testbenches |
| `rom_bytes.data` | ROM image read by the accelerator testbench |

## Simulation

Run these commands from the repository root with the Vivado XSim tools on `PATH`. The accelerator testbench reads `rom_bytes.data` from the current directory.

```sh
xvlog alu.v calc_enc.v calc.v calc_tb.v mac_unit.v regfile.v nn.v tb_nn.v
xelab calc_tb -mt off -s calc_tb_snapshot
xsim calc_tb_snapshot -R
xelab tb_nn -mt off -s tb_nn_snapshot
xsim tb_nn_snapshot -R
```

Vivado 2022.2 passed all 9 calculator cases and all 300 accelerator cases. This version uses the existing Vivado copies of `alu.v` and `nn.v`, whose coefficients match the ROM image. The original submitted Verilog files are preserved in the first commit.

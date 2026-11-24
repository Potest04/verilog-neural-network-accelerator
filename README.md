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

Run these commands from the repository root with Icarus Verilog installed. The accelerator testbench looks for `rom_bytes.data` in the current directory.

```sh
iverilog -g2012 -s calc_tb -o calc.vvp alu.v calc_enc.v calc.v calc_tb.v
vvp calc.vvp

iverilog -g2012 -s tb_nn -o nn.vvp alu.v mac_unit.v regfile.v nn.v tb_nn.v
vvp nn.vvp
```

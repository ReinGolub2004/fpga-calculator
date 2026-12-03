# FPGA Calculator (Basys 3)

A four-function 16-bit integer calculator implemented in SystemVerilog and run on a Digilent Basys 3 (Xilinx Artix-7) board. Operands are entered on the slide switches, the operation is stepped through with push buttons, and the result is shown in decimal on the on-board 7-segment display.

## Features

- Add, subtract, multiply, and divide on 16-bit unsigned operands
- Button-driven input state machine (IDLE -> ENTRY_A -> ENTRY_B -> SELECT_OP -> EXECUTE)
- Rising-edge detection on the buttons so each press advances exactly one step
- Multi-cycle restoring (shift-subtract) divider with divide-by-zero detection
- Time-multiplexed 7-segment driver with binary-to-decimal conversion
- Debug LEDs showing the current opcode, FSM state, done, and error flags

## Architecture

| Module | File | Role |
|---|---|---|
| `top_calc` | `src/top_calc.sv` | Top level: reset, button edge detection, display select, LED debug outputs |
| `input_fsm` | `src/input_fsm.sv` | Steps through operand/opcode entry and issues load and start pulses |
| `calc_datapath` | `src/calc_datapath.sv` | Registers for operand A, operand B, and the opcode |
| `calc_exec_core_pipelined` | `src/calc_exec_core_pipelined.sv` | Execution unit: one-cycle add/sub/mul, 16-iteration divider, busy/done/error handshake |
| `seven_seg_decimal` | `src/seven_seg_decimal.sv` | Converts the value to hundreds/tens/ones and scans the display digits |

## Using it on the board

| Control | Function |
|---|---|
| `btnC` | Reset |
| `btnU` | Next step |
| `btnD` | Load the current switch value |
| `sw[15:0]` | Operand value |
| `sw[15:14]` | Operation in the select step: `00` add, `01` subtract, `10` multiply, `11` divide |

1. Press **btnC** to reset, then **btnU** to start entering operand A.
2. Set the switches and press **btnD** to load A, then **btnU**.
3. Set the switches and press **btnD** to load B, then **btnU**.
4. Set `sw[15:14]` to the operation and press **btnD** to execute.

While entering values the display shows the switch value; after execution it shows the result. The display shows the low 8 bits of the value (0-255). LEDs 3-0 show the opcode, LEDs 7-4 the FSM state, LEDs 14 and 15 are wired to the execution core's done and error (divide-by-zero) flags.

## Simulation

Testbenches are in `sim/`:

- `tb_top_calc.sv` drives the full design through the button sequence for 12 x 3, 32 / 4, and 67 + 2
- `tb_input_fsm.sv` checks the entry state machine on its own
- `tb_calc_datapath.sv` checks the operand and opcode registers

## Building

1. Create a Vivado project targeting the Basys 3 (`xc7a35tcpg236-1`).
2. Add the files in `src/` as design sources and `constraints/Basys3.xdc` as the constraints file.
3. Set `top_calc` as the top module, then run synthesis, implementation, and bitstream generation.

# Sequential Calculator — Verilog

A sequential 4-function calculator implemented in Verilog, designed and tested as part of EECS 270 (Digital Logic Design) at the University of Michigan.

## Overview

Supports addition, subtraction, multiplication, and integer division on 11-bit signed-magnitude numbers. The design uses a finite state machine (FSM) controller paired with a datapath, implemented at the RTL level.

- **Multiplication** — Booth's algorithm
- **Division** — Restoring division algorithm (integer division)
- **Overflow detection** — flagged for all four operations
- **Number format** — input in signed-magnitude, output in two's complement

## Files

| File | Description |
|------|-------------|
| `FourFuncCalc.v` | Top-level FSM controller + datapath |
| `AddSub.v` | Parameterized ripple-carry adder/subtractor |
| `FullAdder.v` | Single-bit full adder |
| `SM2TC.v` | Signed-magnitude to two's complement converter |
| `TC2SM.v` | Two's complement to signed-magnitude converter |
| `Binary_to_7SEG.v` | Decimal 7-segment display driver |
| `Clock_Div.v` | Clock divider module |
| `Project7.v` | FPGA top-level |
| `FourFuncCalc_TB.v` | Testbench |

## Tools

- **Language:** Verilog (RTL)
- **Simulation:** ModelSim
- **FPGA:** Altera DE2-115
# 8-Lane SIMD Processor (mini GPU)

A simple SIMD processor written in SystemVerilog. One program counter and one instruction stream drive 8 lanes; every lane executes the same instruction on its own registers and its own memory, so one instruction produces 8 results in a single cycle. It is verified with a class-based SystemVerilog testbench.

![Architecture](docs/architecture.png)

## Instruction set (16-bit)

| Opcode | Instruction | Meaning (in every lane) |
| --- | --- | --- |
| 0 | NOP | no operation |
| 1 | ADD rd, rs, rt | rd = rs + rt |
| 2 | SUB rd, rs, rt | rd = rs − rt |
| 3 | MUL rd, rs, rt | rd = rs × rt |
| 4 | LOAD rd, addr | rd = mem[addr] |
| 5 | STORE rd, addr | mem[addr] = rd |
| 15 | HALT | stop |

Format: `[15:12]` opcode, `[11:8]` rd, `[7:4]` rs, `[3:0]` rt (address for LOAD/STORE).

## Design

![FSM](docs/fsm.png)

| File | What it does |
| --- | --- |
| `rtl/simd_lane.sv` | One lane: 16 x 16-bit registers, ALU (add, sub, mul), 16-word local memory, host access port |
| `rtl/simd_gpu.sv` | Program memory (32 instructions), PC and control FSM (IDLE, RUN, DONE), 8 lanes created with `generate`, program/data load ports |

- One instruction per cycle in RUN; HALT moves to DONE.
- Each lane has its own memory bank, so all 8 lanes load and store in the same cycle.
- The host (testbench) loads the program and the input data while the processor is idle, and reads results back through a registered read port.

## Verification (class-based)

![Testbench](docs/testbench.png)

The test program computes, in every lane i: `A[i] + B[i]`, `A[i] − B[i]` and `A[i] × B[i]`.

| File | Role |
| --- | --- |
| `tb/gpu_if.sv` | Interface with all DUT signals |
| `tb/gpu_txn.sv` | Transaction: random A and B for each of the 8 lanes, plus the results |
| `tb/generator.sv` | Creates random transactions |
| `tb/driver.sv` | Loads the program once, then for each transaction writes A and B to every lane, starts the processor and waits for `done` |
| `tb/monitor.sv` | Reads the 3 results from every lane after each run |
| `tb/scoreboard.sv` | Computes the expected sum, difference and product and compares all 24 results |
| `tb/environment.sv` | Creates and connects the components, runs them in parallel |
| `tb/tb_top.sv` | Clock, reset, DUT, interface; runs 10 transactions |

Expected output ends with:

```
ALL TESTS PASSED (10 runs x 8 lanes)
```

## How to run

The testbench uses classes, so use a simulator with class support.

**Verilator (5.x)**

```
verilator --binary --timing -Itb --top-module tb_gpu rtl/*.sv tb/gpu_if.sv tb/tb_top.sv
./obj_dir/Vtb_gpu
```

**EDA Playground:** add all files, select SystemVerilog and **Aldec Riviera-PRO**, **Synopsys VCS** or **Siemens Questa**, top module `tb_gpu`.

## Possible extensions

- Lane-ID register so each lane can compute its own addresses
- Multiply-accumulate (MAC) instruction
- Shared memory with a round-robin arbiter
- Branch instructions

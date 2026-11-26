`timescale 1ns/1ps

// =====================================================================
// SIMPLE 8-LANE SIMD PROCESSOR ("mini GPU")
//
//   One program, one PC, 8 lanes.
//   Every lane runs the SAME instruction on ITS OWN registers and memory.
//   So one ADD instruction does 8 additions at the same time.
//
//   Instruction (16 bits):
//     [15:12] opcode   [11:8] rd   [7:4] rs   [3:0] rt
//     LOAD / STORE use [7:0] as the memory address
//
//     0  NOP
//     1  ADD    rd = rs + rt
//     2  SUB    rd = rs - rt
//     3  MUL    rd = rs * rt
//     4  LOAD   rd = mem[addr]
//     5  STORE  mem[addr] = rd
//     15 HALT   stop
//
//   Each lane has 16 registers and its own 16-word memory.
// =====================================================================

// ---------------------------------------------------------------------
// 1. ONE LANE: registers + ALU + small memory
// ---------------------------------------------------------------------
module simd_lane (
    input  logic        clk,
    input  logic        rst,
    input  logic        en,           // 1 = execute instr this cycle
    input  logic [15:0] instr,
    // host access to this lane's memory (used by the testbench)
    input  logic        host_we,
    input  logic [3:0]  host_addr,
    input  logic [15:0] host_wdata,
    output logic [15:0] host_rdata
);
    logic [15:0] regs [0:15];
    logic [15:0] mem  [0:15];

    logic [3:0]  opcode, rd, rs, rt;
    logic [3:0]  addr;

    assign opcode = instr[15:12];
    assign rd     = instr[11:8];
    assign rs     = instr[7:4];
    assign rt     = instr[3:0];
    assign addr   = instr[3:0];       // 16-word memory: low 4 bits of the address

    assign host_rdata = mem[host_addr];

    always_ff @(posedge clk) begin
        if (rst) begin
            for (int i = 0; i < 16; i++) regs[i] <= 0;
        end else if (en) begin
            case (opcode)
                4'd1: regs[rd] <= regs[rs] + regs[rt];      // ADD
                4'd2: regs[rd] <= regs[rs] - regs[rt];      // SUB
                4'd3: regs[rd] <= regs[rs] * regs[rt];      // MUL
                4'd4: regs[rd] <= mem[addr];                // LOAD
                default: ;                                  // NOP, STORE, HALT
            endcase
        end
    end

    // memory write: STORE from the program, or the host when idle
    always_ff @(posedge clk) begin
        if (en && opcode == 4'd5)
            mem[addr] <= regs[rd];                          // STORE
        else if (host_we)
            mem[host_addr] <= host_wdata;
    end
endmodule

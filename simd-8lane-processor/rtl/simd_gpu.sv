`timescale 1ns/1ps

// ---------------------------------------------------------------------
// 2. SIMD CORE: program memory + PC + control FSM + 8 lanes
// ---------------------------------------------------------------------
module simd_gpu (
    input  logic        clk,
    input  logic        rst,
    input  logic        start,        // pulse to run the program
    output logic        done,         // 1 when HALT is reached
    // load the program
    input  logic        prog_we,
    input  logic [4:0]  prog_addr,
    input  logic [15:0] prog_data,
    // load / read lane memories
    input  logic        data_we,
    input  logic [2:0]  data_lane,    // which lane (0..7)
    input  logic [3:0]  data_addr,
    input  logic [15:0] data_wdata,
    output logic [15:0] data_rdata    // read data, 1 clock after data_lane/data_addr
);
    localparam IDLE = 2'd0;
    localparam RUN  = 2'd1;
    localparam DONE = 2'd2;

    logic [15:0] pmem [0:31];         // program memory (32 instructions)
    logic [1:0]  state;
    logic [4:0]  pc;
    logic [15:0] instr;
    logic        run_en;
    logic [127:0] lane_rdata;        // 8 lanes x 16 bits, lane i = bits [i*16 +: 16]

    assign instr      = pmem[pc];
    assign run_en     = (state == RUN) && (instr[15:12] != 4'd15);  // not HALT
    assign done       = (state == DONE);

    // read-back is registered: data appears one clock after the address
    always_ff @(posedge clk)
        data_rdata <= lane_rdata[data_lane*16 +: 16];

    // program loading
    always_ff @(posedge clk) begin
        if (prog_we && state != RUN)
            pmem[prog_addr] <= prog_data;
    end

    // control FSM: one instruction per cycle
    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            pc    <= 0;
        end else begin
            case (state)
                IDLE, DONE: begin
                    if (start) begin
                        pc    <= 0;
                        state <= RUN;
                    end
                end
                RUN: begin
                    if (instr[15:12] == 4'd15)    // HALT
                        state <= DONE;
                    else
                        pc <= pc + 1;
                end
                default: state <= IDLE;
            endcase
        end
    end

    // 8 lanes, all get the same instruction
    genvar i;
    generate
        for (i = 0; i < 8; i++) begin : LANE
            simd_lane L (
                .clk(clk), .rst(rst), .en(run_en), .instr(instr),
                .host_we(data_we && data_lane == i && state != RUN),
                .host_addr(data_addr), .host_wdata(data_wdata),
                .host_rdata(lane_rdata[i*16 +: 16])
            );
        end
    endgenerate
endmodule

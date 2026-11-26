`timescale 1ns/1ps

// ---------------------------------------------------------------------
// Interface
// ---------------------------------------------------------------------
interface gpu_if (input logic clk);
    logic        rst, start, done;
    logic        prog_we;
    logic [4:0]  prog_addr;
    logic [15:0] prog_data;
    logic        data_we;
    logic [2:0]  data_lane;
    logic [3:0]  data_addr;
    logic [15:0] data_wdata, data_rdata;
endinterface

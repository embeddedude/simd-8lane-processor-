`timescale 1ns/1ps

// Class files, in the order they depend on each other
`include "gpu_txn.sv"
`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboard.sv"
`include "environment.sv"

// ---------------------------------------------------------------------
// Top
// ---------------------------------------------------------------------
module tb_gpu;
    logic clk;
    initial clk = 0;
    always #5 clk = ~clk;

    gpu_if vif (clk);

    simd_gpu DUT (
        .clk(clk), .rst(vif.rst), .start(vif.start), .done(vif.done),
        .prog_we(vif.prog_we), .prog_addr(vif.prog_addr), .prog_data(vif.prog_data),
        .data_we(vif.data_we), .data_lane(vif.data_lane), .data_addr(vif.data_addr),
        .data_wdata(vif.data_wdata), .data_rdata(vif.data_rdata)
    );

    environment env;
    localparam NUM_RUNS = 10;

    initial begin
        vif.rst = 1; vif.start = 0; vif.prog_we = 0; vif.data_we = 0;
        vif.prog_addr = 0; vif.prog_data = 0;
        vif.data_lane = 0; vif.data_addr = 0; vif.data_wdata = 0;
        repeat (3) @(negedge clk);
        vif.rst = 0;

        env = new(vif, NUM_RUNS);
        env.run(NUM_RUNS);

        $display("--------------------------------");
        if (env.scb.fail == 0) $display("ALL TESTS PASSED (%0d runs x 8 lanes)", env.scb.pass);
        else                   $display("%0d RUNS FAILED", env.scb.fail);
        $finish;
    end

    initial begin
        #500000;
        $display("TIMEOUT");
        $finish;
    end
endmodule

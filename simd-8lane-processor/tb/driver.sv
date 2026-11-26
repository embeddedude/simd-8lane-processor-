// ---------------------------------------------------------------------
// Driver: loads the program once, then for each transaction
//         writes A and B into every lane and runs the program
// ---------------------------------------------------------------------
class driver;
    virtual gpu_if vif;
    mailbox #(gpu_txn) gen2drv;
    mailbox #(gpu_txn) drv2mon;
    mailbox #(int)     mon_done;      // monitor says "I finished reading"

    function new(virtual gpu_if v, mailbox #(gpu_txn) g, mailbox #(gpu_txn) m, mailbox #(int) d);
        vif      = v;
        gen2drv  = g;
        drv2mon  = m;
        mon_done = d;
    endfunction

    task write_prog(int addr, logic [15:0] instr);
        @(negedge vif.clk);
        vif.prog_we = 1; vif.prog_addr = 5'(addr); vif.prog_data = instr;
        @(negedge vif.clk);
        vif.prog_we = 0;
    endtask

    task write_data(int lane, int addr, logic [15:0] value);
        @(negedge vif.clk);
        vif.data_we = 1; vif.data_lane = 3'(lane); vif.data_addr = 4'(addr); vif.data_wdata = value;
        @(negedge vif.clk);
        vif.data_we = 0;
    endtask

    task load_program();
        write_prog(0, 16'h4100);      // LOAD  r1, [0]      r1 = A
        write_prog(1, 16'h4201);      // LOAD  r2, [1]      r2 = B
        write_prog(2, 16'h1312);      // ADD   r3, r1, r2
        write_prog(3, 16'h2412);      // SUB   r4, r1, r2
        write_prog(4, 16'h3512);      // MUL   r5, r1, r2
        write_prog(5, 16'h5302);      // STORE r3, [2]
        write_prog(6, 16'h5403);      // STORE r4, [3]
        write_prog(7, 16'h5504);      // STORE r5, [4]
        write_prog(8, 16'hF000);      // HALT
    endtask

    task run();
        int ok;
        load_program();
        forever begin
            gpu_txn t;
            gen2drv.get(t);
            for (int i = 0; i < 8; i++) begin
                write_data(i, 0, 16'(t.a[i]));
                write_data(i, 1, 16'(t.b[i]));
            end
            @(negedge vif.clk) vif.start = 1;
            @(negedge vif.clk) vif.start = 0;
            wait (vif.done);
            drv2mon.put(t);           // tell the monitor the run finished
            mon_done.get(ok);         // wait until the monitor has read the results
        end
    endtask
endclass

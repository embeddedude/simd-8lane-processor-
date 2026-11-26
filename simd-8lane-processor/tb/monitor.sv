// ---------------------------------------------------------------------
// Monitor: after each run, reads the results from all 8 lanes
// ---------------------------------------------------------------------
class monitor;
    virtual gpu_if vif;
    mailbox #(gpu_txn) drv2mon;
    mailbox #(gpu_txn) mon2scb;
    mailbox #(int)     mon_done;

    function new(virtual gpu_if v, mailbox #(gpu_txn) d, mailbox #(gpu_txn) s, mailbox #(int) k);
        vif      = v;
        drv2mon  = d;
        mon2scb  = s;
        mon_done = k;
    endfunction

    task read(int lane, int addr, output bit [15:0] value);
        @(negedge vif.clk);
        vif.data_lane = 3'(lane);
        vif.data_addr = 4'(addr);
        @(negedge vif.clk);           // read data is registered: ready next cycle
        value = vif.data_rdata;
    endtask

    task run();
        forever begin
            gpu_txn t;
            drv2mon.get(t);
            for (int i = 0; i < 8; i++) begin
                read(i, 2, t.sum[i]);
                read(i, 3, t.diff[i]);
                read(i, 4, t.prod[i]);
            end
            mon2scb.put(t);
            mon_done.put(1);
        end
    endtask
endclass

// ---------------------------------------------------------------------
// Environment
// ---------------------------------------------------------------------
class environment;
    generator  gen;
    driver     drv;
    monitor    mon;
    scoreboard scb;
    mailbox #(gpu_txn) gen2drv, drv2mon, mon2scb;
    mailbox #(int)     mon_done;

    function new(virtual gpu_if vif, int n);
        gen2drv  = new();
        drv2mon  = new();
        mon2scb  = new();
        mon_done = new();
        gen = new(gen2drv, n);
        drv = new(vif, gen2drv, drv2mon, mon_done);
        mon = new(vif, drv2mon, mon2scb, mon_done);
        scb = new(mon2scb);
    endfunction

    task run(int n);
        fork
            gen.run();
            drv.run();
            mon.run();
            scb.run();
        join_none
        wait (scb.pass + scb.fail == n);
    endtask
endclass

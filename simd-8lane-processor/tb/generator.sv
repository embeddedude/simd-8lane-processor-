// ---------------------------------------------------------------------
// Generator
// ---------------------------------------------------------------------
class generator;
    mailbox #(gpu_txn) gen2drv;
    int count;

    function new(mailbox #(gpu_txn) m, int n);
        gen2drv = m;
        count   = n;
    endfunction

    task run();
        repeat (count) begin
            gpu_txn t = new();
            void'(t.randomize());
            gen2drv.put(t);
        end
    endtask
endclass

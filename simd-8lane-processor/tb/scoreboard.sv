// ---------------------------------------------------------------------
// Scoreboard: computes the right answers and compares
// ---------------------------------------------------------------------
class scoreboard;
    mailbox #(gpu_txn) mon2scb;
    int pass = 0, fail = 0;

    function new(mailbox #(gpu_txn) m);
        mon2scb = m;
    endfunction

    task run();
        forever begin
            gpu_txn t;
            bit ok;
            mon2scb.get(t);
            ok = 1;
            for (int i = 0; i < 8; i++) begin
                if (t.sum[i]  !== 16'(t.a[i] + t.b[i]) ||
                    t.diff[i] !== 16'(t.a[i] - t.b[i]) ||
                    t.prod[i] !== 16'(t.a[i] * t.b[i])) begin
                    ok = 0;
                    $display("FAIL lane %0d: a=%0d b=%0d got sum=%0d diff=%0d prod=%0d",
                             i, t.a[i], t.b[i], t.sum[i], $signed(t.diff[i]), t.prod[i]);
                end
            end
            if (ok) begin
                pass++;
                $display("PASS  run %0d: 8 lanes x (add, sub, mul) correct", pass + fail);
            end else
                fail++;
        end
    endtask
endclass

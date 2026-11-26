// ---------------------------------------------------------------------
// Transaction: inputs and results for all 8 lanes
// ---------------------------------------------------------------------
class gpu_txn;
    rand bit [7:0] a [8];             // A[i] for lane i
    rand bit [7:0] b [8];             // B[i] for lane i
    bit [15:0] sum  [8];              // filled by the monitor
    bit [15:0] diff [8];
    bit [15:0] prod [8];
endclass

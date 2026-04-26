// =============================================================================
// mem_if.sv — Interface for the my_mem RAM
//   * Holds all I/O signals of my_mem
//   * Clocking block "cb" used by the testbench (NOT by the DUT)
//   * DUT modport exposes the RAW signals (no clocking block)
//   * TB  modport exposes the clocking block (for driving) AND the raw read
//     signal (for monitor observation, since cb outputs cannot be sampled)
//   * Assertion: read & write must NEVER be high in the same cycle
// =============================================================================
`timescale 1ns/1ps

interface mem_if (input logic clk);

    // ---- Raw signals (the I/O of my_mem) ----
    logic        write    = 1'b0;
    logic        read     = 1'b0;
    logic [7:0]  data_in  = '0;
    logic [15:0] address  = '0;
    logic [8:0]  data_out = '0;
    // ---- Clocking block (testbench drives/observes ONLY through this) ----
    // Outputs from TB to DUT: write, read, data_in, address
    // Input  to   TB from DUT: data_out
    clocking cb @(posedge clk);
        default input #1step output #0;
        output write;
        output read;
        output data_in;
        output address;
        input  data_out;
    endclocking

    // ---- Modports ----
    // DUT sees raw signals (no clocking block, per HW requirement)
    modport DUT (input  clk, write, read, data_in, address,
                 output data_out);

    // TB sees the clocking block (for driving + sampling inputs)
    // and the raw 'read' signal (for monitor observation, since cb output
    // signals cannot legally be sampled in SystemVerilog).
    modport TB  (clocking cb, input read);

    // ---- Checker: read and write must not be asserted simultaneously ----
    property no_simultaneous_rw;
        @(posedge clk) !(read && write);
    endproperty

    ASSERT_NO_RW : assert property (no_simultaneous_rw)
        else $error("[%0t] ILLEGAL: read=1 and write=1 in the same cycle!", $time);

endinterface

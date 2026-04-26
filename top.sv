// =============================================================================
// top.sv — Testbench top:
//   * Generates a 10 MHz clock (period = 100 ns)
//   * Instantiates interface, DUT, and program block
//   * Dumps waveforms (VPD by default, FSDB / VCD optional)
// =============================================================================
`timescale 1ns/1ps

module top;

    // -------------------------------------------------------------------------
    // 10 MHz clock  ->  period = 100 ns  ->  half-period = 50 ns
    // -------------------------------------------------------------------------
    bit clk = 1'b0;
    always #50 clk = ~clk;

    // -------------------------------------------------------------------------
    // Interface, DUT, Program
    // -------------------------------------------------------------------------
    mem_if  mif (clk);
    my_mem  dut (mif);    // uses mem_if.DUT modport (declared on the module port)
    test    t   (mif);    // uses mem_if.TB  modport (declared on the program port)

    // -------------------------------------------------------------------------
    // Waveform dumping  --  THIS IS WHAT MAKES WAVES SHOW UP
    // -------------------------------------------------------------------------
    initial begin
        // ----- VPD for Synopsys DVE (default) -----
        $vcdplusfile("waves.vpd");
        $vcdpluson(0, top);
        $vcdplusmemon(0, top);

        // ----- FSDB for Synopsys Verdi (uncomment if you have Verdi) -----
        // $fsdbDumpfile("waves.fsdb");
        // $fsdbDumpvars(0, top);
        // $fsdbDumpMDA();   // dump memory/associative arrays

        // ----- Universal VCD (uncomment if you only have GTKWave) -----
        // $dumpfile("waves.vcd");
        // $dumpvars(0, top);
    end

    // -------------------------------------------------------------------------
    // Safety net so the sim can never run forever
    // -------------------------------------------------------------------------
    initial begin
        #100000;
        $display("[%0t] *** SIM TIMEOUT ***", $time);
        $finish;
    end

endmodule

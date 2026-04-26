// =============================================================================
// my_mem.sv — Synchronous 8-bit x 64K RAM with parity
// HW4 modification: DUT now uses an interface (mem_if.DUT modport)
// =============================================================================
`timescale 1ns/1ps

module my_mem (mem_if.DUT mif);

    // 9-bit associative array (bit 8 = even parity, bits 7:0 = data)
    logic [8:0] mem_array [int];

    // Note: the DUT works with the RAW signals from the interface, NOT through
    // the clocking block (per HW spec).
    always @(posedge mif.clk) begin
        if (mif.write)
            mem_array[mif.address] = {^mif.data_in, mif.data_in};
        else if (mif.read)
            mif.data_out = mem_array[mif.address];
    end

endmodule

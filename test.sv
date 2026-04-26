// =============================================================================
// test.sv — Program block: generator + driver + monitor + checker (queues)
//
// Sequence:
//   1) Generate 6 random WRITE transactions
//   2) Generate 6 READ  transactions for the same addresses, in REVERSE order
//   3) Driver pops gen_q and drives the bus through the clocking block
//   4) Monitor watches the bus; when a read fires, samples data_out next cycle
//   5) Checker pairs expected and observed values, calls Transaction.check()
// =============================================================================
`timescale 1ns/1ps

program automatic test (mem_if.TB tb);

    import transaction_pkg::*;

    // --- Queues ---
    Transaction gen_q [$];   // generator -> driver
    Transaction exp_q [$];   // driver    -> checker (expected for each read)
    bit [8:0]   mon_q [$];   // monitor   -> checker (observed data_out)

    localparam int N = 6;

    // -------------------------------------------------------------------------
    // 1) Generator — builds the full transaction stream up front
    // -------------------------------------------------------------------------
    task generate_transactions();
        Transaction t;
        Transaction wr_list [$];

        // 6 writes with random address + random data
        for (int i = 0; i < N; i++) begin
            t          = new();                              // randomizes
            t.is_write = 1;
            // expected = {even_parity, data} — same formula the DUT uses
            t.expected_data = {^t.data_in, t.data_in};
            gen_q.push_back(t);
            wr_list.push_back(t);
            $display("[%0t] GEN WRITE #%0d  addr=0x%04h  data=0x%02h  exp=0x%03h",
                     $time, i, t.address, t.data_in, t.expected_data);
        end

        // 6 reads in REVERSE order, deep-copied from the writes
        for (int i = N-1; i >= 0; i--) begin
            Transaction r;
            r          = wr_list[i].copy();   // deep copy preserves expected_data
            r.is_write = 0;
            gen_q.push_back(r);
            $display("[%0t] GEN READ        addr=0x%04h  exp=0x%03h",
                     $time, r.address, r.expected_data);
        end
    endtask

    // -------------------------------------------------------------------------
    // 2) Driver — pops gen_q and drives the bus through the clocking block
    // -------------------------------------------------------------------------
    task driver();
        Transaction t;
        while (gen_q.size() > 0) begin
            t = gen_q.pop_front();
            @(tb.cb);
            if (t.is_write) begin
                tb.cb.write   <= 1'b1;
                tb.cb.read    <= 1'b0;
                tb.cb.address <= t.address;
                tb.cb.data_in <= t.data_in;
            end
            else begin
                tb.cb.write   <= 1'b0;
                tb.cb.read    <= 1'b1;
                tb.cb.address <= t.address;
                exp_q.push_back(t);   // hand expected over to the checker
            end
        end

        // Drop the bus after the last transaction
        @(tb.cb);
        tb.cb.write <= 1'b0;
        tb.cb.read  <= 1'b0;
    endtask

    // -------------------------------------------------------------------------
    // 3) Monitor — sees a read fire, samples data_out one cycle later
    //    Uses fork/join_none so back-to-back reads aren't missed.
    //    Note: read is a cb output, so we observe the raw interface signal.
    // -------------------------------------------------------------------------
    task monitor();
        forever begin
            @(tb.cb);
            if (tb.read === 1'b1) begin
                fork
                    begin
                        @(tb.cb);                       // DUT updates data_out here
                        mon_q.push_back(tb.cb.data_out);
                    end
                join_none
            end
        end
    endtask

    // -------------------------------------------------------------------------
    // 4) Checker — pairs expected vs. observed and calls Transaction.check()
    // -------------------------------------------------------------------------
    task checker();
        Transaction t;
        int checked = 0;
        while (checked < N) begin
            wait (exp_q.size() > 0 && mon_q.size() > 0);
            t          = exp_q.pop_front();
            t.data_out = mon_q.pop_front();
            t.print_data_out();
            t.check();
            checked++;
        end
    endtask

    // -------------------------------------------------------------------------
    // Main test flow
    // -------------------------------------------------------------------------
    initial begin
        $display("================ HW4 TEST START ================");

        // Safe initial values (drive through cb)
        @(tb.cb);
        tb.cb.write   <= 1'b0;
        tb.cb.read    <= 1'b0;
        tb.cb.address <= '0;
        tb.cb.data_in <= '0;

        // Build the full transaction stream
        generate_transactions();

        // Driver + Monitor run forever; Checker returns after N reads
        fork
            driver();
            monitor();
        join_none

        checker();          // blocks here until 6 reads have been checked

        disable fork;       // stop driver + monitor

        repeat (3) @(tb.cb);

        Transaction::print_error();   // static call, prints final error count

        $display("================ HW4 TEST DONE  ================");
        $finish;
    end

endprogram

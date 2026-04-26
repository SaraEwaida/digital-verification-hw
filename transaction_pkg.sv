// =============================================================================
// transaction_pkg.sv — Package containing the Transaction class
//
// Required methods (from HW4 OOP section):
//   a. Custom constructor that randomizes address and data_in
//   b. print_data_out  — prints time and data_out
//   c. static int error
//   d. static print_error — prints time and error count
//   e. check() — compares expected_data with data_out, increments error
//   f. copy()  — deep copy of the Transaction
// =============================================================================
`timescale 1ns/1ps

package transaction_pkg;

    class Transaction;

        // --- Class variables ---
        rand bit [15:0] address;        // address to read/write
        rand bit [7:0]  data_in;        // data to write
             bit [8:0]  data_out;       // data captured from the DUT
             bit [8:0]  expected_data;  // {parity, data_in} we expect to see
             bit        is_write;       // 1 = write tx, 0 = read tx

        // c) Static error counter (shared by ALL Transaction objects)
        static int error = 0;

        // a) Custom constructor — randomizes address and data_in by default.
        //    Pass do_random=0 when copying so we don't overwrite copied fields.
        function new(bit do_random = 1);
            if (do_random) begin
                if (!this.randomize())
                    $error("[%0t] Transaction::new randomize() failed", $time);
            end
        endfunction

        // b) Print the time and the data_out value
        function void print_data_out();
            $display("[%0t] addr=0x%04h  data_out=0x%03h",
                     $time, address, data_out);
        endfunction

        // d) Static function — print time and total error count
        static function void print_error();
            $display("--------------------------------------------------");
            $display("[%0t] TOTAL ERRORS = %0d", $time, error);
            $display("--------------------------------------------------");
        endfunction

        // e) Self-check — increments static error on mismatch
        function void check();
            if (expected_data !== data_out) begin
                error++;
                $display("[%0t] MISMATCH at addr=0x%04h : expected=0x%03h  got=0x%03h",
                         $time, address, expected_data, data_out);
            end
            else begin
                $display("[%0t] MATCH    at addr=0x%04h : data=0x%03h",
                         $time, address, data_out);
            end
        endfunction

        // f) Deep copy — returns a brand new Transaction with copied fields
        function Transaction copy();
            Transaction t;
            t = new(.do_random(0));     // construct WITHOUT randomizing
            t.address       = this.address;
            t.data_in       = this.data_in;
            t.data_out      = this.data_out;
            t.expected_data = this.expected_data;
            t.is_write      = this.is_write;
            return t;
        endfunction

    endclass

endpackage

`timescale 1ns/1ps
//Mohammad Ewais 1220053

package trans_pkg;
    class Transaction;
        rand logic [15:0] address;
        rand logic [7:0]  data_in;
        logic [8:0]  data_out;
        logic [8:0]  expected_data;
        static int error = 0;

        //custom constructor

	function new();
    	    address = $urandom();
    	    data_in = $urandom();
    	    expected_data = {^data_in, data_in};
    	    data_out = 9'h000;
	endfunction
        //print data_out and time
        function void print_data_out();
            $display("[TIME=%0t] DATA_OUT = %0h", $time, data_out);
        endfunction

        //print error count
        static function void print_error();
            $display("[TIME=%0t] TOTAL ERRORS = %0d", $time, error);
        endfunction

        //Check expected_datavs data_out
        function void check();
            if (data_out !== expected_data) begin
                error++;
                $display("FAIL | Time=%0t | Address=%0h | Data_in=%0h | Expected=%0h | Actual=%0h",
                         $time, address, data_in, expected_data, data_out);
            end
            else begin
                $display("PASS | Time=%0t | Address=%0h | Data_in=%0h | Expected=%0h | Actual=%0h",
                         $time, address, data_in, expected_data, data_out);
            end
        endfunction

        //deep copy function
        function Transaction deep_copy();
            Transaction copy_tr;
            copy_tr = new();

            copy_tr.address=this.address;
            copy_tr.data_in=this.data_in;
            copy_tr.data_out=this.data_out;
            copy_tr.expected_data = this.expected_data;

            return copy_tr;
        endfunction

    endclass

endpackage

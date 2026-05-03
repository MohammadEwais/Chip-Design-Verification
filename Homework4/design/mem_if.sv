`timescale 1ns/1ps
// Mohammad Ewais 1220053

interface mem_if(input bit clk);

    logic write;
    logic read;
    logic [7:0]  data_in;
    logic [15:0] address;
    logic [8:0]  data_out;

    //Checker inside interface:
    //stop read and write in same transaction
    always @(posedge clk) begin
        if (read && write) begin
            $display("ERROR | Time=%0t | Read and Write are both 1 in the same transaction", $time);
        end
    end

    //Clocking block for the testbench
    clocking cb @(posedge clk);
        output write;
        output read;
        output data_in;
        output address;
        input  data_out;
    endclocking

    //design doesnt use the clocking block
    modport DUT (
        input  clk,
        input  write,
        input  read,
        input  data_in,
        input  address,
        output data_out
    );

    // Testbench is the one that uses clocking block
    modport TEST (
        clocking cb
    );

endinterface

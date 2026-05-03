`timescale 1ns/1ps
// Mohammad Ewais 1220053

module top;

    bit clk;
    mem_if mem_bus(clk);
    my_mem dut(mem_bus.DUT);
    test tb(mem_bus.TEST);

    initial begin
        $fsdbDumpfile("waves.fsdb");
        $fsdbDumpvars(0, top);
    end

    //clock is = 10 MHz
    //freq: 10 MHz
    //period: 100 ns
    //half period = 50 ns
    initial begin
        clk = 0;
        forever #50 clk = ~clk;
    end

endmodule

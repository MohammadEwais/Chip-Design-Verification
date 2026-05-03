`timescale 1ns/1ps
// Mohammad Ewais 1220053

module my_mem(mem_if.DUT mem_bus);

    // 9-bit associative array
    logic [8:0] mem_array [logic [15:0]];

    always @(posedge mem_bus.clk) begin
        if (mem_bus.write) begin
            mem_array[mem_bus.address] = {^mem_bus.data_in, mem_bus.data_in};
        end
        else if (mem_bus.read) begin
            mem_bus.data_out = mem_array[mem_bus.address];
        end
    end

endmodule

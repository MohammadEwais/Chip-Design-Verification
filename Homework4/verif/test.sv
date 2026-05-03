`timescale 1ns/1ps
// Mohammad Ewais 1220053

import trans_pkg::*;

program automatic test(mem_if.TEST mem_bus);

    localparam Number_Of_Tests = 6;

    Transaction gen_q[$];
    Transaction drv_q[$];
    Transaction exp_q[$];
    Transaction out_q[$];

    initial begin
        $display("\n\nStart HW4 Memory Test\n");

        mem_bus.cb.write <= 0;
        mem_bus.cb.read<= 0;
        mem_bus.cb.data_in <= 8'h00;
        mem_bus.cb.address <= 16'h0000;

        generate_transactions();
        fork
            driver();
            monitor();
            checker();
        join
    end

    //generate transactions and push them into queues
    task generate_transactions;
        Transaction tr;

        for (int i = 0; i < Number_Of_Tests; i++) begin
            tr = new();

            gen_q.push_back(tr.deep_copy());
            drv_q.push_back(tr.deep_copy());
            exp_q.push_back(tr.deep_copy());
        end
    endtask

task driver;
    Transaction tr;

    while (drv_q.size() > 0) begin
        tr = drv_q.pop_front();

        @mem_bus.cb;
        mem_bus.cb.address <= tr.address;
        mem_bus.cb.data_in <= tr.data_in;
        mem_bus.cb.write   <= 1;
        mem_bus.cb.read    <= 0;

        @mem_bus.cb;
        mem_bus.cb.write   <= 0;
        mem_bus.cb.read    <= 0;
    end

    for (int i = 0; i < gen_q.size(); i++) begin
        tr = gen_q[i];

        @mem_bus.cb;
        mem_bus.cb.address <= tr.address;
        mem_bus.cb.write   <= 0;
        mem_bus.cb.read    <= 1;

        @mem_bus.cb;
        mem_bus.cb.read    <= 0;
    end
@mem_bus.cb;
@mem_bus.cb;
endtask

task monitor;
    Transaction tr;

    repeat (Number_Of_Tests * 2 + 3) begin
        @mem_bus.cb;
    end

    repeat (Number_Of_Tests) begin
        tr = new();
        tr.data_out = mem_bus.cb.data_out;
        out_q.push_back(tr);
        tr.print_data_out();

        @mem_bus.cb;
        @mem_bus.cb;
    end
endtask

 task checker;
    Transaction tr;
    Transaction exp_tr;

    $display(" Test# | Address | Data_in | Expected | Actual | Result");
    $display("----------------------------------------------------------");

    repeat (Number_Of_Tests) begin
        wait (out_q.size() > 0);

        tr     = out_q.pop_front();
        exp_tr = exp_q.pop_front();

        tr.expected_data = exp_tr.expected_data;
        tr.address       = exp_tr.address;
        tr.data_in       = exp_tr.data_in;

        tr.check();
    end

    $display("----------------------------------------------------------");
    Transaction::print_error();

    if (Transaction::error == 0)
        $display("\nPASSED\n");
    else
        $display("\nFAILED\n");

    #100;
    $finish;
endtask
endprogram

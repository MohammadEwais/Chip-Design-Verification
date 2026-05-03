`timescale 1ns/1ps
module adder_tb;
	// Dynamic Parameters
    localparam WIDTH= 8;
    localparam Number_Of_Tests= 100;
	
    logic clk;
    logic reset;
    logic [WIDTH-1:0] in1, in2;
    logic [WIDTH:0] sum;

    logic [WIDTH-1:0] in_q1[$];
    logic [WIDTH-1:0] in_q2[$];
    logic [WIDTH-1:0] log_q1[$];
    logic [WIDTH-1:0] log_q2[$];
    logic [WIDTH:0] expected_q[$];
    logic [WIDTH:0] out_q[$];

    adder #(.WIDTH(WIDTH)) dut(.clk(clk),.reset(reset),.in1(in1),.in2(in2),.sum(sum));
    
    initial begin
        $fsdbDumpfile("waves.fsdb");
        $fsdbDumpvars(0, adder_tb);
     end
  	//clock 
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
      logic [WIDTH-1:0] random1,random2;

        in1= 0;
        in2= 0;
        reset= 1;

        repeat (Number_Of_Tests) begin
            random1= $urandom_range(0,255);
            random2= $urandom_range(0,255);
          
			//insert value into queues
            in_q1.push_back(random1);
            in_q2.push_back(random2);

            log_q1.push_back(random1);
            log_q2.push_back(random2);

            expected_q.push_back(random1+random2);
        end

        #12;
        reset= 0;

      $display("\n\n");
        
      $display("Start");

        fork
          	// tasks
            driver();
            monitor();
            check_results();
        join
    end

	//Task 1: Driver
    task driver;
        logic [WIDTH-1:0] val1, val2;

        wait (reset == 0);

        while (in_q1.size() > 0 && in_q2.size() >0) begin
            val1= in_q1.pop_front();
            val2= in_q2.pop_front();

            @(posedge clk);
	    #1;
	    in1=val1;
	    in2=val2;
        end
    endtask

	//Task 2: Monitor
    task monitor;
        wait(reset == 0);

        repeat(5) @(posedge clk);
		//Number of tests
        repeat(Number_Of_Tests) begin
            @(posedge clk);
	    #1;
            out_q.push_back(sum);
        end
    endtask

	//Task 3: Checker 
    task check_results;
        logic [WIDTH-1:0] in1_log, in2_log;
        logic [WIDTH:0] exp_val, out_val;
        int error_count;
        int test_number;
      
		//Counter initializations
        error_count= 0;
        test_number= 0;

        
      //output variables to be printed  
      $display(" Test# | input1 |  input2 | Expected | Actual | Result");
        

    	repeat (Number_Of_Tests) begin
    		wait (out_q.size() > 0);

    		test_number++;
          	// valaues to be compared
    		in1_log = log_q1.pop_front();
    		in2_log = log_q2.pop_front();
    		exp_val = expected_q.pop_front();
    		out_val = out_q.pop_front();

    		$display("Test %0d:", test_number);
    		$display("    In1=%0d    In2=%0d    Expected=%0d    Actual=%0d    Result=%s", in1_log, in2_log, exp_val, out_val,(out_val !== exp_val) ? "FAIL":"PASS");
          $display("---------------------------------");
          	//increment error
    		if (out_val !== exp_val)
        		error_count++;
		end

        //same values 
        if (error_count == 0)
          $display(" PASSED ");
        else
          $display("FAILED\nTest Status: Errors = %0d", error_count);
        
      $display("\n\n");

      $finish;
    endtask
endmodule 

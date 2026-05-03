`timescale 1ns/1ps
//Mohammad Ewais 1220053
module my_mem_tb;

	
  //definitions    
  logic clk;  
  logic write;
  logic read;    
  logic [7:0]  data_in;    
  logic [15:0] address;   
  logic [8:0]  data_out;
	
  //Dynamic array: 6 addresses to write (random)
  logic [15:0] address_array[6];

  //Dynamic array: 6 bytes to write (random)
  logic [7:0] data_to_write_array[6];

  //Accociative array of data
  logic [7:0] data_read_expect_assoc [logic [15:0]];

  logic error_counter;

  //Dynamic sized queue
  logic [7:0] data_read_queue[$];  

  int i;

    
  my_mem dut (.clk(clk),.write(write),.read(read),.data_in(data_in),.address(address),.data_out(data_out));
  
  initial begin
    
    $fsdbDumpfile("waves.fsdb");
    $fsdbDumpvars(0, my_mem_tb);
	
  end

  // clock 
  initial begin
      clk= 0;
      forever #5 clk= ~clk;
  end

  initial begin
  	// Initialization 
    write=0;
    read=0;
    data_in= 8'h00;
    address =16'h0000;
    error_counter= 0;

    //Fill the arrays with random values
    for (i= 0; i < 6; i++) begin
    	address_array[i] = $urandom_range(16'h0000, 16'hFFFF);
        data_to_write_array[i] = $urandom_range(8'h00, 8'hFF);
        data_read_expect_assoc[address_array[i]] = data_to_write_array[i];
    end

    //Print address_array
//     $display("\nRandom valued address_array:\n"); 
//     for (i= 0; i < 6; i++)
//       $display("address_array[%0d] = %h",i, address_array[i]);

    
    //Print data_to_write_array
//     $display("\nRandom valued data_to_write_array:\n");
//     for (i= 0; i < 6; i++)
//       $display("data_to_write_array[%0d] = %h",i , data_to_write_array[i]);

    // Print data_read_expect_assoc 
//     $display("\ndata_read_expect_assoc:\n");
//     for (i= 0; i < 6; i++)
//       $display("address %h,  expected data = %h", address_array[i], data_read_expect_assoc[address_array[i]]);

        
     //Write in normal order
//      $display("\nWriting:\n");   
     for (i= 0; i < 6; i++) begin
       
     	@(negedge clk);
        	address= address_array[i];
           	data_in= data_to_write_array[i];
            write= 1;
           	read= 0;

            @(posedge clk);   
       //$display("Writing  #%0d: address= %h, data= %h", i, address, data_in);
       
            	@(negedge clk);
            		write= 0;
        end

        
    //Read all in reverse 
    for (i= 5; i >=0; i--) begin   
     	@(negedge clk);
        	address= address_array[i];
           	read= 1;
           	write= 0;

            @(posedge clk); 
           		#1;

            	//Push inside queue
           		data_read_queue.push_back(data_out[7:0]);

            	//Self-checking comparison
//       			if (i>=5) //Just to print it once
//                   $display("\nSELF CHECKING COMPARISON (in reverse):\n");

            	if (data_out[7:0] !== data_read_expect_assoc[address_array[i]]) begin
                	error_counter++;
//                   $display("Wrong: address= %h, expected= %h, Actual= %h",address_array[i],data_read_expect_assoc[address_array[i]],data_out[7:0]);
            	end 
//        			else begin
//                   $display("Correct: address= %h, expected= %h, Actual= %h",address_array[i],data_read_expect_assoc[address_array[i]],data_out[7:0]);
//             	end

            	@(negedge clk);
            	read= 0;
     end

     //Print data_read_queue and error counter
    $display("\ndata_read_queue:\n");
    
    for (i= 0; i < data_read_queue.size(); i++)
    	$display("data_read_queue[%0d]= %h", i, data_read_queue[i]);

     
    $display("\nerror_counter= %0d\n\n", error_counter);
 

    #20;
    $finish;
 end

endmodule

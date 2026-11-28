/*
testbench for binary serach module
tests reset, different possible inputs into the system that are in the RAM file,
tests changing the serach value mid way through computation, value that is not in the RAM
file, holding the start signal for longer after done computing, and reset int he middle of sreaching 
*/

`timescale 1ns / 1ps
module bs_tb();
	logic clk, start, reset;
   logic [7:0] num;
   logic done, found;
   logic [4:0] location;
	
	// call binary sreach moduel to test
   bs dut1 (.* );
	
	// create fake clock
   parameter CLOCK_PERIOD = 20;	
	initial begin	
		clk = 0;	
      forever #(CLOCK_PERIOD/2) clk = ~clk;
   end


	initial begin
		clk = 0; start = 0; reset = 0; num = 0; reset = 1; repeat(2) @(posedge clk); // test reset
      reset = 0; repeat(2) @(posedge clk);
		
		// test all possible values that are in RAM
      for (int i = 0; i <= 31; i++) begin
			num = i; start = 1; @(posedge clk);
         start = 0; wait(done); @(posedge clk);
         $display("finding %0d | found: %b | location: %d", i, found, location);
      end

		// number thats not in the memory 
		// found shouldn't be true
		// location would stay the same
      num = 8'd50; start = 1; @(posedge clk); 
		start = 0; wait(done); @(posedge clk);
      $display("finding 50 (can't find) | found: %b | location: %d", found, location); repeat(5) @(posedge clk);
		
		// testing if swithcing the value in middle of serach will switch value to find 
      num = 8'd10; start = 1; @(posedge clk); // try to find 10 so at address 10 
		start = 0; repeat(2) @(posedge clk); // only go until middle of finding address
      num = 8'd0; wait(done); @(posedge clk); // switch the number to 0 should just keep og number
      $display("trying to find 10 but swtich to 0 halfway| found: %b | location: %d", found, location); repeat(5) @(posedge clk);
      
		// keeping start signal true even after serach is completed to make srue it stays in done state
		num = 8'd25; start = 1; wait(done); repeat(10) @(posedge clk); 
      $display("held start for longer than needed, done signal: %b", done);
      start = 0; repeat(5) @(posedge clk); // make sure after not holding it done signal turns off
		$display("start not pressed anymore, done signal: %b", done);
		
      num = 8'd12; start = 1; @(posedge clk); 
		start = 0; repeat(2) @(posedge clk); 
      reset = 1; @(posedge clk); // test reset in the middle of finding address
      reset = 0; @(posedge clk); // found just give you found is 0 and lcoation is 0
      $display("pressed reset so found should be 0: found: %b", found);

      $stop;
    end

endmodule 
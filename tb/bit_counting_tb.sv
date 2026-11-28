/*
testbench for bit_counting module
tests reset, the 9 different counts, changing value mid computation, 
pressing start value even after computation is finished, pressing reset button in the middle
of computation
*/
module bit_counting_tb();
   parameter n = 8;
   logic clk, start, reset;
   logic [n-1:0] num;
   logic [n-1:0] result;
	logic done;
	
	// call bit_counting moduel to test
   bit_counting #(.n(n)) dut2 (.*);
	
	// create fake clock
   parameter CLOCK_PERIOD = 20;	
	initial begin	
		clk = 0;	
      forever #(CLOCK_PERIOD/2) clk = ~clk;
   end

   initial begin
		clk = 0; start = 0; reset = 0; num = 0; reset = 1; repeat(2) @(posedge clk); // test reset
      reset = 0; repeat(2) @(posedge clk);
		
		// 8 count
      num <= 8'b11111111; start <= 0; @(posedge clk); 
		start <= 1; @(posedge clk)
		start <= 0; wait(done); @(posedge clk); 
      $display("ognumber: %8b | ones: %0d", num, result);
      repeat(3) @(posedge clk);
		
		// 7 count
      num <= 8'b01111111; 
      start <= 0; @(posedge clk); 
		start <= 1; @(posedge clk)
		start <= 0; wait(done); @(posedge clk); 
      $display("ognumber: %8b | ones: %0d", num, result);
      repeat(3) @(posedge clk);
		
		// 6 count
      num <= 8'b00111111; 
      start <= 0; @(posedge clk); 
		start <= 1; @(posedge clk)
		start <= 0; wait(done); @(posedge clk); 
      $display("ognumber: %8b | ones: %0d", num, result);
      repeat(3) @(posedge clk);
		
		// 5 count
      num <= 8'b00011111; 
      start <= 0; @(posedge clk); 
		start <= 1; @(posedge clk)
		start <= 0; wait(done); @(posedge clk); 
      $display("ognumber: %8b | ones: %0d", num, result);
      repeat(3) @(posedge clk);
		
		// 4 count
      num <= 8'b00001111; 
      start <= 0; @(posedge clk);
		start <= 1; @(posedge clk)
		start <= 0; wait(done); @(posedge clk); 
      $display("ognumber: %8b | ones: %0d", num, result);
      repeat(3) @(posedge clk);
		
		// 3 count
      num <= 8'b00000111; 
      start <= 0; @(posedge clk); 
		start <= 1; @(posedge clk)
		start <= 0; wait(done); @(posedge clk); 
      $display("ognumber: %8b | ones: %0d", num, result);
      repeat(3) @(posedge clk);
		
		// 2 count
      num <= 8'b00000011; 
      start <= 0; @(posedge clk); 
		start <= 1; @(posedge clk)
		start <= 0; wait(done); @(posedge clk); 
      $display("ognumber: %8b | ones: %0d", num, result);
      repeat(3) @(posedge clk);
		
		// 1 count
      num <= 8'b00000001; 
      start <= 0; @(posedge clk); 
		start <= 1; @(posedge clk)
		start <= 0; wait(done); @(posedge clk); 
      $display("ognumber: %8b | ones: %0d", num, result);
      repeat(3) @(posedge clk);
		
		// 0 count
      num <= 8'b00000000; 
      start <= 0; @(posedge clk); 
		start <= 1; @(posedge clk)
		start <= 0; wait(done); @(posedge clk); 
      $display("ognumber: %8b | ones: %0d", num, result);
      repeat(3) @(posedge clk);
		
		// changing the number during counting phase shouldsn't change the number that you are
		// counting bc have saved copy 
      num <= 8'b11110000; start = 0; @(posedge clk); 
		start <= 1; @(posedge clk); 
		start <= 0; repeat(3) @(posedge clk); // wait few clock cycles
      num <= 8'b00000000; wait(done);@(posedge clk); // change number to smth else -> should calcualte og number
      $display("og: 11110000 | changed: 00000000 mid-way | count: %0d", result);
      repeat(3) @(posedge clk);
		
		// pressing down the start button even after computation is one
      num <= 8'b10101010; start = 0; @(posedge clk);
		start <= 1; wait(done); // press the start button forever
      repeat(5) @(posedge clk); // make sure it doesn't infinetly loop and stays at done state 
		$display("start is still held down | Output: %0d | done LED is %b", result, done);
      start <= 0; repeat(3) @(posedge clk); // let go 
		$display("start is let go | Output: %0d | done LED is %b", result, done);
      
		//pressing reset button in the middle of computation
      num <= 8'b11111111; start = 0; @(posedge clk);
		start <= 1; @(posedge clk);
		start <= 0; repeat(4) @(posedge clk);  // wait until half way done 
      reset <= 1; @(posedge clk); // press reset button 
      reset <= 0; repeat(2) @(posedge clk); // should have 0 as result and done is off
      $display("press reset button | Output: %0d | done LED is %b", result, done);
		
      num <= 8'b11001100; start = 0; @(posedge clk);
		start <= 1; @(posedge clk); 
		start <= 0; wait(done); @(posedge clk); 
      $display("og number: %8b | count: %0d", num, result);

      $stop; 
    end

endmodule 
// Tests if input is delayed two clock cycles
module meta_stability_tb();
	logic  d,clk;
	logic q;
	
	
	meta_stability dut(d,clk,q);
	
	parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;	// Forever toggle the clock
	end
	

	initial begin	
		                         @(posedge clk);	
		d <= 0;                  @(posedge clk); 
										 @(posedge clk);
		d <= 1;                  @(posedge clk);// Tests the key for metastability
										 @(posedge clk);
	   d <= 0;                  @(posedge clk);
										 @(posedge clk);
			
		$stop; // End the simulation.	
	end	
	
endmodule
	
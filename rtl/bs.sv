/*
main module for binary search system
inputs are one bit clock(clk), one bit start signal is signal the start ofo the search (start),
one bit reset, 8 bit input number to find in RAM (num)
outputs are one bit done signal to signal theend of search, one bit found signal to signify that the
serach is done, 5 bit number that has the location/ address of the input value in the RAM (location)
*/
module bs (clk, num, start, reset, done, location, found);
	input logic clk, start, reset;
	input logic [7:0] num;
	output logic done, found;
	output logic [4:0] location;
	
	// create the status and control signals
	logic low_gt_high, a_lt_add, a_eq_add;
	logic load, update_low, update_high,load_loc, found_true, found_false;
	
	// calls datapath and controller of binary serach
	bs_datapath bsdp (.*);
	bs_control bscl (.*);
endmodule
	
	
	
	
	

/*
bs_datapath implements data storage and manipulation for binary serach module
inputs are one bit clock (clk),one bit reset, 8 bit input number to find in RAM (num),
control signals/ inputs from controller
one bit load to load initial "variables", one bit update_low to update low bound to be the middle address +1
obe bit update_high to update the upper bound to middle address -1, load_loc to save the address where the value was found,
found_true for signaling that found should become true, found_false for signaling that found should be false
output logic is 5 bit location where the value is found, one bit found signal to signal if value is found in RAM,
one bit low_gt_high to signal if the value is not in RAM, one bit a_lt_add to signal when to update bounds, 
one bit a_eq_add to singal when sreach found the value in RAM 
*/
module bs_datapath(clk,reset, num,location, found,low_gt_high, a_lt_add, a_eq_add, load, update_low, update_high,load_loc, found_true, found_false);
	input logic clk,reset;
	input logic [7:0] num;
	output logic [4:0] location;
	output logic found;
	output logic low_gt_high, a_lt_add, a_eq_add;
	input logic load, update_low, update_high,
					load_loc, found_true, found_false;
	
	// create inner "variables" logic 
	logic [4:0] min, max,mid; // used to store the upper and lower bound and middle address 
	logic [7:0] data; // values that we get from the RAM
	logic [7:0] target; // copy of the data so taht changing input value doesn't change serach 
	assign mid = (min + max) / 2; // middle address is always the min+max divided by 2
	
	// use wizard ram module to find the value stored at the middle address
	// since we aren't writing anything the write enable should be off
	// and data shouldn't matter because we aren't writing anything
	// RAm file is initialized with my_array
	RAM32x8 ram (.address(mid),.clock(clk),.data(8'b0), .wren(1'b0), .q(data) );
	
	always_ff @(posedge clk) begin
		  // in the idle state set found and location to both be 0 
		  // since we didnt' find aything yet
		  if (reset) begin
            found <= 1'b0;
            location <= 5'd0; 
        end
		  // when loading/ initializing values
		  // set the minimum to 0 and maximum tot he max address that you can have on RAM
		  // found to 0 because nothing is found yet
		  // target to num because we don't want it to change through out the serach
        if (load) begin
            min <= 5'd0;
            max <= 5'd31;
            found <= 1'b0;
				target <= num;
        end else begin
				// if we are supposed to update the lower bound take the middle address and add one to it
            if (update_low)  min <= mid + 1;
				// if we are supposed to update the upper bound take the middle address and subtract one to it
            if (update_high) max <= mid - 1;
        end
        
		  // if there is a load location signal bt the middle address signal (the one that we are looking at) into the 
		  // location -> because we found the value in the RAM 
        if (load_loc)   location <= mid;
		  // turn found to true 
        if (found_true) found <= 1'b1;
		  // turn found to false
		  else if(found_false) found <= 1'b0;
    end
	
	// assign the status signals (seen from the controller)
	// low_gt_high when the min bound is greater than max bound so when it crosses over
	// or when the middle address is at 0 and you want to set the higher bound to -1, or when the middle is at the maximum address vaue
	// vaklue and you want to set the lower boudn to 32 which isn't possible
	assign low_gt_high = (min > max)|((mid == 5'd0 && a_lt_add) || (mid == 5'd31 && ~a_eq_add && ~a_lt_add));
	assign a_lt_add = (target < data); // a_lt_add is true when the input data is smaller than the value that we got from the RAM at address mid
	assign a_eq_add = (target == data); // true when input value is the same as the value that we got from RAM as address mid
	
endmodule
	
			
			
					 
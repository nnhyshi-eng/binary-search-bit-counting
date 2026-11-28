/*
bs_control implements the fsm control logic for binary serach through a one port ram
inputs are one bit clock (clk), one bit start to signal start of serach, one bit reset
the status signals/ additional inputs are one bit low_gt_high to signify that the value is not in the RAM
one bit a_lt_add that is true when the max needs to be updated to the middle value -1. 
one bit a_eq_add when the value is found in the RAM
outputs are one bit done to signify that the serach process is over and control signals that are
all one bit.
update_low which updates the lower bound to the middle address +1, update high which updates the upper bound to the
middle address -1, load_loc which saves the location of the found value address, found_true which signals found to be true
found_false which signals found to be false, load to signal the loading of the initial values, 
*/
module bs_control (low_gt_high, a_lt_add, a_eq_add, update_low, update_high, load, load_loc, clk, start, reset, found_true, done,found_false);
	input logic clk, start,reset;
	output logic done;
	
	input logic low_gt_high, a_lt_add, a_eq_add;
	output logic update_low, update_high, load_loc, found_true, load, found_false;
	
	//state encoding
	// ps -> present state, ns-> next state
	
	enum logic [1:0] {s_idle, s_load, s_search, s_done} ps,ns;
	
	// next state logic
	// wait until start is true and then start to use binary serach to find given value
	// they stay at done signal until start signal is released
	always_comb begin
		case(ps)
			s_idle: ns = start ? s_load : s_idle;
			s_load: ns = s_search;
			s_search: ns = (low_gt_high | a_eq_add) ? s_done : s_load;
			s_done: ns = start ? s_done : s_idle;
			default : ns = s_idle;
		endcase
	end
	
	// syncronus reset
	always_ff @(posedge clk) begin
		if(reset) ps <= s_idle;
		else ps <= ns;
	end
	
	// output logic -> control signals that are used in ASMD
	// followed created ASMD chart 
	assign load = (ps == s_idle) & start;
	assign update_low = (ps == s_search) & ~low_gt_high & ~a_eq_add & ~a_lt_add;
	assign update_high = (ps == s_search) & ~low_gt_high & ~a_eq_add & a_lt_add;
	assign load_loc = (ps == s_search) & ~low_gt_high & a_eq_add;
	assign found_true = (ps == s_search) & ~low_gt_high & a_eq_add;
	assign done = (ps == s_done);
	assign found_false = (ps == s_done) & ~start;
endmodule


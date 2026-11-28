/*
bit_counting_controller module implements the fsm control logic for
counting the number of 1s in a given value
inputs are one bit reset(reset), start signal to start calculation (start), 
checking if lsb of A is 1 (a_0), if A is equal to 0 (a_eq_0) and also one bit clock (clk)
outputs are control signals one bit rs_A that signals A to shift tothe right by one, incr_r which is a signal
to increment the result by one, loadA which signals to load the input value into A, loadR which signals loading 0 into result
and one bit done to signal that the system is done computing
*/
module bit_counting_controller #(parameter n = 2) (reset, start, clk, rs_A, incr_r, loadA, loadR, a_0, a_eq_0, done);
	input logic reset, start, a_0, a_eq_0, clk;
	output logic rs_A, incr_r, loadA, loadR, done;
	
	// state encoding 
	// S1 -> idle state, S2 -> counting, S3 -> done
	// ps -> present state, ns -> next state
	enum logic [1:0] {S1, S2, S3} ps,ns;
	
	// next state logic
	// wait until start is true then count until A is equal to 0
	// then stay in done until the start signal is released
	always_comb begin
		case(ps)
			S1: ns = start ?  S2 : S1;
			S2: ns = a_eq_0 ? S3 : S2;
			S3: ns = start ? S3 : S1;
		endcase 
	end
	
	//output logic -> control signals that are used in datapath
	assign rs_A = (ps == S2);
	assign incr_r = (ps == S2) & (~a_eq_0) & a_0;
	assign loadA = (ps == S1) & ~start;
	assign loadR = (ps == S1);
	assign done = (ps == S3);
	
	// synchronus reset to idle state/ S1
	always_ff @(posedge clk) begin
		if (reset) ps <= S1;
		else ps <= ns;
	end
	
endmodule
 
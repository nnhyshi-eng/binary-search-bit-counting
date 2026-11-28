/*
implements the data storage and manipulation for bit counting module
inputs are one bit clock (clk), rs_A -> signals to shift to the right by one,
incr_r -> signals to increment result, loadA -> signals to load new input into A, 
loadR-> signals are load 0 into result, and n bit num that has the input value 
outputs are a_0 -> signals if lsb is 0, a_eq_0 -> signals if A if equal to 0
and n bit result that hold the count of the number of 1 bits seen
*/
module bit_counting_datapath #(parameter n = 2) (clk, rs_A, incr_r, loadA, loadR, a_0, a_eq_0, result, num);
	output logic a_0, a_eq_0;
	input logic rs_A, incr_r, loadA, loadR,clk;
	input logic [n-1:0] num;
	output logic [n-1:0] result;
	
	// logic to hold the input value
	// so that changing the value mid way doesnt affect system
	// and to hold the shrinking/ shifting number
	logic [n-1:0] A;
	
	// handles the state updates
	always_ff @(posedge clk) begin
		// load A to the number given
		if (loadA) A <= num;
		// load result to 0 at the beginning of the system
      if (loadR) result <= '0;
		// right shift A by one padding msb with a 0
      else if (rs_A) begin 
          A <= {1'b0, A[n-1:1]};
          if (incr_r) result <= result + 1; // increment the result/ count by one if the lsb is was 1
      end
    end
	
	// status signals
	assign a_0 = (A[0] == 1); // true when lsb of A is 1 
	assign a_eq_0 = (A == '0); // true when a equals to 0 
endmodule 
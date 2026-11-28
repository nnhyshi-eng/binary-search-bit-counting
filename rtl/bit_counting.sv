/*
main module for bit_counting combines both the control and datapath
counts the number of 1s in a number
Inputs are one bit clock (clk), one bit start to start counting (start), one bit reset (reset)
and n bit input number to count number of 1s from
outputs are n bit wide result for the final count, and on bit done signal to signify that the counting is done
*/
module bit_counting #(parameter n = 2) (clk, num, result, start, reset, done);
	input logic clk;
	input logic [n-1:0] num;
	output logic [n-1:0] result;
	input logic start, reset;
	output logic done;
	
	// create status and control signals
	logic a_0, a_eq_0;
	logic rs_A, incr_r, loadA, loadR;
	
	// call the controller and datapath module
	bit_counting_controller #(.n(n)) btc (.*);
	bit_counting_datapath #(.n(n)) bcd (.*);
endmodule 
	
	
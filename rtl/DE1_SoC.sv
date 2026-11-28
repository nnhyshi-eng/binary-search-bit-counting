/*
Top level module
Combines all modules to create final system
*/
module DE1_SoC (CLOCK_50, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, KEY, LEDR, SW); 	
    input  logic        CLOCK_50; // 50MHz clock.	
    output logic  [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5; 		
    output logic  [9:0] LEDR; 		
    input  logic  [3:0] KEY; 
    input  logic  [9:0] SW;
	
    // turn off the hex displays we don't use 
    assign HEX2 = 7'b1111111;
    assign HEX3 = 7'b1111111;
    assign HEX4 = 7'b1111111;
    assign HEX5 = 7'b1111111;
    
	 // turn off the leds that we don't use
    assign LEDR[8:1] = 8'b0;
	
    // since the keys could become meta stable put them through two flip flops
    logic stable_key0, stable_key3; // create logic to store stable keys 
	 // call meta stability module for the two keys
    meta_stability ms  (.d(KEY[0]), .clk(CLOCK_50), .q(stable_key0));
    meta_stability ms1 (.d(KEY[3]), .clk(CLOCK_50), .q(stable_key3));
	 
	 // create parameter n for the bit counting module
	 // needs how many bits its going to be counting
    parameter n = 8;
	 // create lgic to store the count of number of 1 bits
    logic [n-1:0] bc_result;
	 // create logic to store the done signal of bit counting
    logic bc_done;
    // instantiate the bit counting module
    bit_counting #(.n(n)) bc (.clk(CLOCK_50), .num(SW[7:0]), .result(bc_result), .start(~stable_key3), .reset(~stable_key0), .done(bc_done));
	
	 // create logic for the done and found signals along with the location found in the RAM
    logic bs_done, bs_found;
    logic [4:0] bs_location;
    
	 // call binary serach module 
    bs bs1 (.clk(CLOCK_50), .num(SW[7:0]), .start(~stable_key3), .reset(~stable_key0), 
        .done(bs_done), .location(bs_location), .found(bs_found));
		  
	 // logic to store final lofic used for the hex display 
    logic [3:0] display_hex0;
    logic [3:0] display_hex1;
    
	 // when switch 9 is true do binary serach if false do bit counting
    assign display_hex0 = SW[9] ? bs_location[3:0] : bc_result[3:0];
	 
	 // hex 1 display off when sw9 is off -> don't need
    assign display_hex1 = SW[9] ? {3'b0, bs_location[4]} : 4'b0000;
	 
	 // use sw9 to choose between the done signals for each system
	 // sw9 true for binary serach false for bit counting
    assign LEDR[9] = SW[9] ? bs_done: bc_done;
	 
	 // fiound signal is only for binary serach so when sw9 is false the led should be off
    assign LEDR[0] = SW[9] ? bs_found : 1'b0;
	 
	 // call the seg7 display on final results that should be displayed on the hex display
	 // outputs the led combinations for that hex number
    seg7 s1 (.hex(display_hex0), .leds(HEX0));
    seg7 s2 (.hex(display_hex1), .leds(HEX1));

endmodule 
// File Name: Project7.v
module Project7
(
    input CLOCK_50,
    input [17:0] SW,
    input [3:0] KEY, 
    output [6:0] HEX7, HEX6, HEX5, HEX4,
    output [6:0] HEX3, HEX2, HEX1, HEX0,
    output [8:0] LEDG
);

  wire Overflow;

// Instantiate Clock_Div module
  wire [36:0] CLOCKS;
  Clock_Div cd (CLOCK_50, CLOCKS);
  wire clk;
  assign clk = CLOCKS[10];

  wire Add, Subtract, Multiply, Divide, Equals, C;
  assign Add = ~SW[17] & ~KEY[3];
  assign Subtract = ~SW[17] & ~KEY[2];
  assign Multiply = ~SW[17] & ~KEY[1];
  assign Divide = ~SW[17] & ~KEY[0];
  assign Equals = SW[17] & ~KEY[3];
  assign C = SW[17] & ~KEY[0];

  wire [10:0] Number = SW[10:0];
  wire signed [10:0] Result;
  
  FourFuncCalc myCalculator
  (
    .Clock(clk),
    .Clear(C),
    .Equals(Equals),
    .Add(Add),
    .Subtract(Subtract),
    .Multiply(Multiply),
    .Divide(Divide),
    .Number(Number),
    .Result(Result),
    .Overflow(Overflow)
  );

  wire NumberTooLarge;
  wire ResultTooLarge;

  Binary_to_7SEG #(.W(11)) NumberDisplay(Number, 0, HEX7, HEX6, HEX5, HEX4, NumberTooLarge);
  Binary_to_7SEG #(.W(11)) ResultDisplay(Result, 1, HEX3, HEX2, HEX1, HEX0, ResultTooLarge);

  assign LEDG[8] = Overflow;
  assign LEDG[7:0] = 8'b0;

endmodule // Project7
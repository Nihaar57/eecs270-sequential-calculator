`timescale 1ns/1ns
module FourFuncCalc_TB;

    parameter W = 11;
    
    reg Clock, Clear, Equals, Add, Subtract, Multiply, Divide;
    reg [W-1:0] Number;
    wire signed [W-1:0] Result;
    wire Overflow;

    FourFuncCalc #(.W(W)) DUT (
        .Clock(Clock),
        .Clear(Clear),
        .Equals(Equals),
        .Add(Add),
        .Subtract(Subtract),
        .Multiply(Multiply),
        .Divide(Divide),
        .Number(Number),
        .Result(Result),
        .Overflow(Overflow)
    );

    always #5 Clock = ~Clock;

    initial begin
        Clock = 0;
        Clear = 0; Equals = 0; Add = 0; Subtract = 0;
        Multiply = 0; Divide = 0;
        Number = 0;

        // Reset
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;

        // Test 1: simple subtraction 10 - 3 (expect 7)
        Number = 11'd10;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd3;
        Subtract = 1;
        @(posedge Clock); #1;
        Subtract = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;

        // Test 2: subtraction resulting in zero 5 - 5 (expect 0)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd5;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd5;
        Subtract = 1;
        @(posedge Clock); #1;
        Subtract = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;

        // Test 3: subtraction resulting in negative 3 - 10 (expect -7)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd3;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd10;
        Subtract = 1;
        @(posedge Clock); #1;
        Subtract = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;

        // Test 4: subtract negative from positive
        // 999 - (-999) = 1998 → OVERFLOW
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd999;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'b10000000000 | 11'd999; // -999 in signed magnitude
        Subtract = 1;
        @(posedge Clock); #1;
        Subtract = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;

        // Test 5: subtract positive from negative
        // -999 - 999 = -1998 → OVERFLOW
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'b10000000000 | 11'd999; // -999 in signed magnitude
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd999;
        Subtract = 1;
        @(posedge Clock); #1;
        Subtract = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;

        // Test 6: add overflow positive + positive
        // 999 + 999 = 1998 → OVERFLOW
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd999;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd999;
        Add = 1;
        @(posedge Clock); #1;
        Add = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;

        // Test 7: add overflow negative + negative
        // -999 + (-999) = -1998 → OVERFLOW
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'b10000000000 | 11'd999; // -999
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'b10000000000 | 11'd999; // -999
        Add = 1;
        @(posedge Clock); #1;
        Add = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;

        // Test 8: chain subtraction 20 - 5 - 5 (expect 10)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd20;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd5;
        Subtract = 1;
        @(posedge Clock); #1;
        Subtract = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd5;
        Subtract = 1;
        @(posedge Clock); #1;
        Subtract = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;

        // Test 9: add then subtract 10 + 5 - 3 (expect 12)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd10;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd5;
        Add = 1;
        @(posedge Clock); #1;
        Add = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd3;
        Subtract = 1;
        @(posedge Clock); #1;
        Subtract = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;

        // Test 10: operation switching + then - then = (expect subtraction)
        // 10 + * - = should do subtraction: 10 - 3 = 7
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd10;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd3;
        Add = 1;
        @(posedge Clock); #1;
        Add = 0;
        Multiply = 1;
        @(posedge Clock); #1;
        Multiply = 0;
        Subtract = 1;
        @(posedge Clock); #1;
        Subtract = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;

        // Test 11: simple multiplication 3 x 2 (expect 6)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd3;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd2;
        Multiply = 1;
        @(posedge Clock); #1;
        Multiply = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        repeat(50) @(posedge Clock); #1;  

        // Test 12: multiplication by zero 5 x 0 (expect 0)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd5;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd0;
        Multiply = 1;
        @(posedge Clock); #1;
        Multiply = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        repeat(50) @(posedge Clock); #1;

        // Test 13: multiplication by one 7 x 1 (expect 7)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd7;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd1;
        Multiply = 1;
        @(posedge Clock); #1;
        Multiply = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        repeat(50) @(posedge Clock); #1;

        // Test 14: negative x positive -3 x 2 (expect -6)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'b10000000011; // -3 in SM
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd2;
        Multiply = 1;
        @(posedge Clock); #1;
        Multiply = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        repeat(50) @(posedge Clock); #1;

        // Test 15: negative x negative -3 x -2 (expect 6)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'b10000000011; // -3 in SM
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'b10000000010; // -2 in SM
        Multiply = 1;
        @(posedge Clock); #1;
        Multiply = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        repeat(50) @(posedge Clock); #1;

        // Test 16: simple division 7 / 2 (expect 3)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd7;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd2;
        Divide = 1;
        @(posedge Clock); #1;
        Divide = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        repeat(100) @(posedge Clock); #1;

        // Test 17: division by 1 5 / 1 (expect 5)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd5;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd1;
        Divide = 1;
        @(posedge Clock); #1;
        Divide = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        repeat(100) @(posedge Clock); #1;

        // Test 18: division resulting in 0 3 / 7 (expect 0)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd3;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd7;
        Divide = 1;
        @(posedge Clock); #1;
        Divide = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        repeat(100) @(posedge Clock); #1;

        // Test 19: negative / positive -6 / 2 (expect -3)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'b10000000110; // -6 in SM
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd2;
        Divide = 1;
        @(posedge Clock); #1;
        Divide = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        repeat(100) @(posedge Clock); #1;

        // Test 20: negative / negative -6 / -2 (expect 3)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'b10000000110; // -6 in SM
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'b10000000010; // -2 in SM
        Divide = 1;
        @(posedge Clock); #1;
        Divide = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        repeat(100) @(posedge Clock); #1;

        // Test 21: positive / negative 6 / -2 (expect -3)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd6;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'b10000000010; // -2 in SM
        Divide = 1;
        @(posedge Clock); #1;
        Divide = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        repeat(100) @(posedge Clock); #1;

        // Test 22: divide by zero 7 / 0 (expect overflow)
        Clear = 1;
        @(posedge Clock); #1;
        Clear = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd7;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        @(posedge Clock); #1;
        @(posedge Clock); #1;
        Number = 11'd0;
        Divide = 1;
        @(posedge Clock); #1;
        Divide = 0;
        Equals = 1;
        @(posedge Clock); #1;
        Equals = 0;
        repeat(200) @(posedge Clock); #1;

    end

endmodule
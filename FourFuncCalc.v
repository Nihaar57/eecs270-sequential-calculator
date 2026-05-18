// File Name: FourFuncCalcTemplate.v
module FourFuncCalc
  #(parameter W = 11)             // Default bit width
  (
    input Clock,
    input Clear,                   // C button
    input Equals,                  // = button: displays result so far
    input Add,                     // + button
    input Subtract,                // - button
    input Multiply,                // x button (times)
    input Divide,                  // / button (division quotient)
    input [W-1:0] Number,          // Must be entered in signed-magnitude on SW[W-1:0]
    output signed [W-1:0] Result,  // Calculation result in two's complement
    output Overflow                // Indicates result can't be represented in W bits 
  );
  localparam WW = 2 * W;           // Double width for Booth multiplier
  localparam BoothIter = $clog2(W);// Width of Booth Counter

  
//****************************************************************************************************
// Datapath Components
//****************************************************************************************************


//----------------------------------------------------------------------------------------------------
// Registers
// For each register, declare it along with the controller commands that
// are used to update its state following the example for register A
//----------------------------------------------------------------------------------------------------
	
	reg signed [W-1:0] A;			// Accumulator
	wire CLR_A, LD_A, OVF;		// CLR_A: A <= 0; LD_A: A <= Q
	wire LD_N; // signal to determine when the second number must be loaded to do the specified operation

	wire M_LD, P_LD, PM_ASR, M_CTR_DN;
	wire D_LD, D_OP;

	reg [W-1:0] N_SM; // N_SM register
	reg signed [W-1:0] N_TC; // N_TC register
	reg Ovf_reg; // Register to keep track of overflow
	wire [W-1:0] N_SM_ABS; 
	assign N_SM_ABS = {1'b0, N_SM[W-2:0]}; // |N_SM| register

	// multiply and divide registers (later)
	reg [W-1:0] D; // D (w bits)
	reg [W-1:0] QCounter; // Qsgn + QCounter (W bits)
	reg signed [WW+1:0] PM; // combined P and M and m-1 and PSgn register
	reg [BoothIter-1:0] MCounter; // MCounter (BoothIter bits)
	wire signed [W-1:0] R; // adder subtractor output
	wire MulOvf = (PM[WW+1:W+1] != {(W+1){PM[W]}});



  
//----------------------------------------------------------------------------------------------------
// Number Converters
// Instantiate the three number converters following the example of SM2TC1
//----------------------------------------------------------------------------------------------------

	wire signed [W-1:0] NumberTC;	// Two's complement of Number
	SM2TC #(.width(W)) SM2TC1(Number, NumberTC);

	// TC2SM1 (division)
	wire [W-1:0] D_SM;
	wire TC2SM_Ovf;
	TC2SM #(.width(W)) TC2SM1(A, D_SM, TC2SM_Ovf);

	wire [W-1:0] D_SM_ABS; // D_SM_ABS wire
	assign D_SM_ABS = {1'b0, D_SM[W-2:0]};

	// SM2TC2 (division)
	wire signed [W-1:0] Q_TC; // Q_TC wire
	wire QSgn = A[W-1] ^ N_SM[W-1];  
	SM2TC #(.width(W)) SM2TC2({QSgn, QCounter[W-2:0]}, Q_TC);


//----------------------------------------------------------------------------------------------------
// MUXes
// Use conditional assignments to create the various MUXes
// following the example for MUX Y1
//----------------------------------------------------------------------------------------------------
	

	// Y3
	wire SEL_D;
	wire signed [W-1:0] Y3;
	assign Y3 = SEL_D? D : A;

	// Y1
	wire SEL_P;
	wire signed [W-1:0] Y1; 									
	assign Y1 = SEL_P? PM[WW:W+1] : Y3;	// 1: Y1 = P; 0: Y1 = Y3

	// Y2
	wire signed [W-1:0] Y2;
	assign Y2 = SEL_D? N_SM_ABS: N_TC;
	
	// Y4
	wire SEL_M;
	wire signed [W-1:0] Y4;
	assign Y4 = SEL_M? PM[W:1] : R;

	// Y5
	wire SEL_Q;
	wire signed [W-1:0] Y5;
	assign Y5 = SEL_Q? Q_TC : Y4;

	// Y6
	wire SEL_N;
	wire signed [W-1:0] Y6;
	assign Y6 = SEL_N? Y2 : Y5;

	// Y7 (division)
	wire SEL_A;
	wire signed [W-1:0] Y7;
	assign Y7 = SEL_A? D_SM_ABS : R;

  
//----------------------------------------------------------------------------------------------------
// Adder/Subtractor 
//----------------------------------------------------------------------------------------------------

	wire c0;
	wire ovf;					// Overflow
	AddSub #(.W(W)) AddSub1(Y1, Y2, c0, R, ovf);
	wire PSgn = R[W-1] ^ ovf;		// Corrected P Sign on Adder/Subtractor overflow


//****************************************************************************************************
/* Datapath Controller
   Suggested Naming Convention for Controller States:
     All names start with X (since the tradtional Q connotes quotient in this project)
     XAdd, XSub, XMul, and XDiv label the start of these operations
     XA: Prefix for addition states (that follow XAdd)
     XS: Prefix for subtraction states (that follow XSub)
     XM: Prefix for multiplication states (that follow XMul)
     XD: Prefix for division states (that follow XDiv)
*/
//****************************************************************************************************


//----------------------------------------------------------------------------------------------------
// Controller State and State Labels
// Replace ? with the size of the state registers X and X_Next after
// you know how many controller states are needed.
// Use localparam declarations to assign labels to numeric states.
// Here are a few "common" states to get you started.
//----------------------------------------------------------------------------------------------------

	reg [4:0] X, X_Next;

	localparam XInit    = 5'd0;  // Power-on state (A == 0)
	localparam XClear   = 5'd1;  // Pick numeric assignments
	localparam XLoadA   = 5'd2;
	localparam XResult  = 5'd3;
	localparam XALoadN  = 5'd4;
	localparam XDoAdd   = 5'd5;
	localparam XSLoadN  = 5'd6;
	localparam XDoSub   = 5'd7;
	localparam XOvf     = 5'd8;
	localparam XAdd     = 5'd9;
	localparam XSub     = 5'd10;
	localparam XMul     = 5'd11; // further multiplication states
	localparam XMLoadN  = 5'd12;
	localparam XMCheck  = 5'd13;
	localparam XMAdd    = 5'd14;
	localparam XMSub    = 5'd15;
	localparam XMMore   = 5'd16;
	localparam XMNext   = 5'd17;
	localparam XMDone   = 5'd18;
	localparam XDiv     = 5'd19; // further division states
	localparam XDLoadN  = 5'd20;
	localparam XDCheck  = 5'd21;
	localparam XDSub    = 5'd22;
	localparam XDDone   = 5'd23;
	

//----------------------------------------------------------------------------------------------------
// Controller State Transitions
// This is the part of the project that you need to figure out.
// It's best to use ModelSim to simulate and debug the design as it evolves.
// Check the hints in the lab write-up about good practices for using
// ModelSim to make this "chore" manageable.
// The transitions from XInit are given to get you started.
//----------------------------------------------------------------------------------------------------

	always @*
	case (X)
		XInit:
			if (Clear)
				X_Next <= XInit;
			else if (Equals)
				X_Next <= XLoadA;
			else if (Add)
				X_Next <= XAdd;
			else if (Subtract)
				X_Next <= XSub;
			else if (Multiply)
				X_Next <= XMul;
			else if (Divide)
				X_Next <= XDiv;
			else
				X_Next <= XInit;
		XClear:
			if (Clear)
				X_Next <= XClear;
			else
				X_Next <= XInit;
		XLoadA:
			if (Clear)
				X_Next <= XClear;
			else 
				X_Next <= XResult;
		XResult:
			if (Clear)
				X_Next <= XClear;
			else if (Add)
				X_Next <= XAdd;
			else if (Subtract)
				X_Next <= XSub;
			else if (Multiply)
				X_Next <= XMul;
			else if (Divide)
				X_Next <= XDiv;
			else
				X_Next <= XResult;
		XAdd:
			if (Clear)
				X_Next <= XClear;
			else if (Equals)
				X_Next <= XALoadN;
			else if (Subtract)
				X_Next <= XSub;
			else if (Multiply)
				X_Next <= XMul;
			else if (Divide)
				X_Next <= XDiv;
			else
				X_Next <= XAdd;
		XALoadN:
			if (Clear)
				X_Next <= XClear;
			else
				X_Next <= XDoAdd;
		XDoAdd:
			if (Clear)
				X_Next <= XClear;
			else if (ovf)
				X_Next <= XOvf;
			else
				X_Next <= XResult;
		XSub:
			if (Clear)
				X_Next <= XClear;
			else if (Equals)
				X_Next <= XSLoadN;
			else if (Add)
				X_Next <= XAdd;
			else if (Multiply)
				X_Next <= XMul;
			else if (Divide)
				X_Next <= XDiv;
			else
				X_Next <= XSub;
		XSLoadN:
			if (Clear)
				X_Next <= XClear;
			else
				X_Next <= XDoSub;
		XDoSub:
			if (Clear)
				X_Next <= XClear; 
			else if (ovf)
				X_Next <= XOvf;
			else
				X_Next <= XResult;
		XOvf:
			if (Clear)
				X_Next <= XClear;
			else
				X_Next <= XOvf;
		XMul:
			if (Clear)
				X_Next <= XClear;
			else if (Equals)
				X_Next <= XMLoadN;  
			else if (Add)
				X_Next <= XAdd;
			else if (Subtract)
				X_Next <= XSub;
			else if (Divide)
				X_Next <= XDiv;
			else
				X_Next <= XMul;
		XMLoadN:
			if (Clear)
				X_Next <= XClear;
			else
				X_Next <= XMCheck;
		XMCheck:
			if (Clear)
				X_Next <= XClear;
			else if (~PM[1] & PM[0])
				X_Next <= XMAdd;
			else if (PM[1] & ~PM[0])
				X_Next <= XMSub;
			else
				X_Next <= XMNext;  // NOP
		XMAdd:
			if (Clear)
				X_Next <= XClear;
			else
				X_Next <= XMNext;
		XMSub:
			if (Clear)
				X_Next <= XClear;
			else
				X_Next <= XMNext;
		XMNext:
			if (Clear)
				X_Next <= XClear;
			else
				X_Next <= XMMore;
		XMMore:
			if (Clear)
				X_Next <= XClear;
			else if (MCounter == 'd0)
				X_Next <= XMDone;
			else 
				X_Next <= XMCheck;
		XMDone:
			if (Clear)
				X_Next <= XClear;
			else if (MulOvf)
				X_Next <= XOvf;
			else 
				X_Next <= XResult;
		XDiv:
			if (Clear)
				X_Next <= XClear;
			else if (Equals)
				X_Next <= XDLoadN;  
			else if (Add)
				X_Next <= XAdd;
			else if (Subtract)
				X_Next <= XSub;
			else if (Multiply)
				X_Next <= XMul;
			else
				X_Next <= XDiv;
		XDLoadN:
			if (Clear)
				X_Next <= XClear;
			else
				X_Next <= XDCheck;
		XDCheck:
			if (Clear)
				X_Next <= XClear;
			else if (D[W-1])
				X_Next <= XDDone;
			else
				X_Next <= XDSub;
		XDSub:
			if (Clear)
				X_Next <= XClear;
			else
				X_Next <= XDCheck;
		XDDone:
			if (Clear)
				X_Next <= XClear;
			else
				X_Next <= XResult;
	endcase
  
  
//----------------------------------------------------------------------------------------------------
// Initial state on power-on
// Here's a freebie!
//----------------------------------------------------------------------------------------------------

	initial begin
		X <= XClear;
		A <= 'd0;
		N_TC <= 'd0;
		N_SM <= 'd0;
		QCounter <= 'd0;
		MCounter <= W; 
		PM <= 'd0;     			//WW+1'd0;
		Ovf_reg <= 'd0;
		D <= 'd0;
	end


//----------------------------------------------------------------------------------------------------
// Controller Commands to Datapath
// No freebies here!
// Using assign statements, you need to figure when the various controller
// commands are asserted in order to properly implement the datapath
// operations.
//----------------------------------------------------------------------------------------------------

	assign CLR_A = (X == XClear);
	assign LD_A = (X == XDoAdd) || (X == XDoSub) || (X == XMDone) || (X == XDDone); // load result of operations into A register
	assign LD_N = (X == XALoadN) || (X == XSLoadN) || (X == XMLoadN) || (X == XDLoadN); // load second number into A register
	assign OVF = (X == XOvf);
	// multiply signals
	assign M_LD = (X == XMLoadN);
	assign P_LD = (X == XMAdd) || (X == XMSub);
	assign PM_ASR = (X == XMNext);
	assign M_CTR_DN = (X == XMNext);
	// division signals
	assign D_LD = (X == XDLoadN);
	assign D_OP = (X == XDSub);
	// the following sels are for multiply and divide: nothing to do with add sub.
	assign SEL_P = (X == XMAdd) || (X == XMSub);
	assign SEL_D = (X == XDSub);
	assign SEL_M = (X == XMDone);
	assign SEL_Q = (X == XDDone); 
	assign SEL_A = (X == XDLoadN);
	// selN is high initally when we want to load the number into A
	assign SEL_N = (X == XLoadA);
	assign c0 = (X == XDoSub) || (X == XMSub) || (X == XDSub);


//----------------------------------------------------------------------------------------------------  
// Controller State Update
//----------------------------------------------------------------------------------------------------

	always @(posedge Clock)
		if (Clear)
			X <= XClear;
		else
			X <= X_Next;

      
//----------------------------------------------------------------------------------------------------
// Datapath State Update
// This part too is your responsibility to figure out.
// But there is a hint to get you started.
//----------------------------------------------------------------------------------------------------

	wire signed [W:0] ZERO;
	assign ZERO = 'd0;

	always @(posedge Clock)
	begin
		N_TC <= LD_N ? NumberTC : N_TC;
		N_SM <= LD_N ? Number : N_SM;
		A <= CLR_A ? 0 : (SEL_N ? NumberTC : (LD_A ? Y6 : A));
		Ovf_reg <= CLR_A ? 0 : ((X == XMDone) ? MulOvf : (LD_A ? ovf : (LD_N ? 0 : Ovf_reg)));
		if (Clear) begin
			PM <= 'd0;
		end
		else begin
			PM <= (M_LD ? $signed({ZERO, A, 1'b0}) : (P_LD ? $signed({PSgn, R, PM[W:0]}) : (PM_ASR ? PM >>> 1 : PM)));
		end
		MCounter <= M_LD ? W : (M_CTR_DN ? MCounter - 1 : MCounter);
		QCounter <= D_LD ? {W{1'b1}} : (D_OP ? QCounter + 1 : QCounter);
		D <= D_LD ? Y7 : (D_OP ? R : D);
	end

 
//---------------------------------------------------------------------------------------------------- 
// Calculator Outputs
// The two outputs are Result and Overflow, get it?
//----------------------------------------------------------------------------------------------------
	assign Result = A;
	assign Overflow = OVF && Ovf_reg;


endmodule // FourFuncCalc
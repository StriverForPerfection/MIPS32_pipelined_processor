`include "MIPS32_top.sv"

module test_MIPS;

reg clk, reset;

	MIPS32_processor Maindark(.clk(clk), .reset(reset));

initial begin
clk = 1'b0; reset = 1'b1;
 
#40 reset = 1'b0;	//This line is repeated here such that I can make reset
		//equal to zero after some time without being in the repeat cycle.
end

initial begin
	forever begin

		#20 clk = ~clk; 
	end
end


//Initialization of the values inside RegBank.

initial begin

// Encoding of the bits of OPCode of the instruction
	//R_Type
	parameter ADD = 6'b000000;
	parameter SUB = 6'b000001;
	parameter MUL = 6'b000010;
	parameter DIV = 6'b000011;

	parameter SLL = 6'b000100;
	parameter SRL = 6'b000101;
	parameter SRA = 6'b000110;

	parameter SLLV = 6'b000111;
	parameter SRLV = 6'b001000;
	parameter SRAV = 6'b001001;
	
	parameter AND = 6'b001010;
	parameter OR = 6'b001011;

	//I_Type
	parameter ADDI = 6'b001100;
	parameter SUBI = 6'b001101;
	parameter SLI = 6'b001110;
	parameter SRI = 6'b001111;

	parameter LW = 6'b010000;
	parameter SW = 6'b010001;
	
	parameter BEQZ = 6'b010010;
	parameter BNEQZ = 6'b010011;
	
	//J-type
	parameter JMP = 6'b010100;
	
		//RR_type tests
		Maindark.IF_stage.IR_Mem[0] = 32'b00000000010000000010000000000000; //32'b000000 00010 00000 00100 00000 000000; ADD
		Maindark.IF_stage.IR_Mem[1] = 32'b00000000010010010010100000000001; //32'b000000 00010 01001 00101 00000 000001; SUB
		Maindark.IF_stage.IR_Mem[2] = {6'b0, 5'd7, 5'd4, 5'd20, 5'b0, MUL}; // This writing style works! and is A LOT easier.
		Maindark.IF_stage.IR_Mem[3] = {6'b0, 5'd7, 5'd4, 5'd21, 5'b0, DIV};

		Maindark.IF_stage.IR_Mem[4] = {6'b0, 5'd0, 5'd6, 5'd22, 5'd3, SLL};	//SHAMT bits only required for shift operations.
		Maindark.IF_stage.IR_Mem[5] = {6'b0, 5'd0, 5'd6, 5'd23, 5'd5, SRL};
		Maindark.IF_stage.IR_Mem[6] = {6'b0, 5'd0, 5'd6, 5'd23, 5'd4, SRA};

		Maindark.IF_stage.IR_Mem[7] = {6'b0, 5'd9, 5'd6, 5'd23, 5'b0, SLLV};
		Maindark.IF_stage.IR_Mem[8] = {6'b0, 5'd10, 5'd6, 5'd23, 5'b0, SRLV};
		Maindark.IF_stage.IR_Mem[9] = {6'b0, 5'd10, 5'd6, 5'd23, 5'b0, SRLV};

		Maindark.IF_stage.IR_Mem[10] = {6'b0, 5'd10, 5'd6, 5'd23, 5'b0, AND};
		Maindark.IF_stage.IR_Mem[11] = {6'b0, 5'd10, 5'd6, 5'd23, 5'b0, OR};

		//RM_type tests
		Maindark.IF_stage.IR_Mem[12] = 32'b00110001110110100000000000011000; //32'b001100 01110 11000 00000 00000 011000; //ADDI 24 to the value at reg 14 and store at reg 26
		Maindark.IF_stage.IR_Mem[13] = {SUBI, 5'd9, 5'd6, 16'd5};
		Maindark.IF_stage.IR_Mem[14] = {SLI, 5'd9, 5'd6, 16'd5};
		Maindark.IF_stage.IR_Mem[15] = {SRI, 5'd9, 5'd6, 16'd5};

		Maindark.IF_stage.IR_Mem[16] = {LW, 5'd9, 5'd6, 16'd5};	//Load the value at the fifth location of memory INTO reg 6
		Maindark.IF_stage.IR_Mem[17] = {SW, 5'd9, 5'd6, 16'd5};	//Store the value at reg 6 into the (value at reg 9 + imm)th location of memory.
		
		//Just some filler instructions.
		Maindark.IF_stage.IR_Mem[18] = {ADDI, 5'd9, 5'd6, 16'd5};
		Maindark.IF_stage.IR_Mem[19] = {ADDI, 5'd9, 5'd6, 16'd8};

		Maindark.IF_stage.IR_Mem[20] = {6'b0, 5'd9, 5'd6, 5'd23, 5'b0, OR};
		Maindark.IF_stage.IR_Mem[21] = {6'b0, 5'd9, 5'd8, 5'd25, 5'b0, OR};


		Maindark.IF_stage.IR_Mem[22] = {6'b0, 5'd9, 5'd6, 5'd23, 5'b0, AND};
		Maindark.IF_stage.IR_Mem[23] = {6'b0, 5'd9, 5'd6, 5'd23, 5'b0, OR};
		Maindark.IF_stage.IR_Mem[24] = {6'b0, 5'd9, 5'd8, 5'd25, 5'b0, OR};

		//RAW data hazard test (works!)
		Maindark.IF_stage.IR_Mem[25] = {6'b0, 5'd3, 5'd5, 5'd25, 5'b0, ADD};
		Maindark.IF_stage.IR_Mem[26] = {6'b0, 5'd25, 5'd2, 5'd26, 5'b0, ADD};
		Maindark.IF_stage.IR_Mem[27] = {ADDI, 5'd26, 5'd2, 16'd5};	//time = 1000
		Maindark.IF_stage.IR_Mem[28] = {6'b0, 5'd26, 5'd2, 5'd25, 5'b0, SLLV};

		//Load-use data hazard test (finally works!!!)
		Maindark.IF_stage.IR_Mem[29] = {LW, 5'd18, 5'd2, 16'd5};	//load into R18 the value in memory at (R2 + 5).
		Maindark.IF_stage.IR_Mem[30] = {6'b0, 5'd2, 5'd5, 5'd25, 11'b0};

		//Branch data hazard test (works!)
		Maindark.IF_stage.IR_Mem[31] = {BEQZ, 5'd9, 5'd6, 16'd5};
		Maindark.IF_stage.IR_Mem[32] = {BNEQZ, 5'd9, 5'd6, 16'd2};

		Maindark.IF_stage.IR_Mem[33] = 32'b00011000001010100000000000000111; //32'b000110 00001 01010 00110 00000 000000; //SLL
		Maindark.IF_stage.IR_Mem[34] = {6'b0, 5'd10, 5'd5, 5'd20,5'b0, MUL}; // This writing style works! and is A LOT easier.		
		Maindark.IF_stage.IR_Mem[35] = {ADDI, 5'd15, 5'd6, 16'd8};

	end	

endmodule


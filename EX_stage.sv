module EX(
	
	input[9:0] ID_EX_PC_plus,
	input[2:0] ID_EX_type,
	input[31:0] ID_EX_IR,

	input[31:0] ID_EX_rs,
	input[31:0] ID_EX_rt,
	input[31:0] ID_EX_imm,

	output reg [31:0] EX_ALUout,
	output reg [31:0] EX_rt,
	output reg [31:0] EX_jump_addr,
	output reg EX_branch_flag, EX_jump_flag,
	output reg [2:0] EX_type,
	output reg [31:0] EX_IR,
	output reg [31:0] EX_imm);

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
	
	// Instruction type encoding
	parameter RR_type = 3'b000;
	parameter RM_type = 3'b001;
	parameter load_type = 3'b010;
	parameter store_type = 3'b011;
	parameter branch_type = 3'b100;
	parameter jump_type = 3'b101;
	parameter hlt_type = 3'b110;

	assign EX_imm = ID_EX_imm;
always_comb begin

	EX_branch_flag = 1'b0;
	EX_jump_flag = 1'b0;
	EX_jump_addr = ID_EX_PC_plus; // Just a default value to set it to if no jump will occur.
	EX_type = ID_EX_type;
	EX_IR = ID_EX_IR;
	EX_rt = ID_EX_rt;

	EX_ALUout = 32'bz;	//default value.

	case(ID_EX_type)	//According to instruction type, we will determine which values to search for in the OPCode.		
		
		RR_type: begin
			case(ID_EX_IR[5:0])
				ADD: EX_ALUout = ID_EX_rs + ID_EX_rt;  
				SUB: EX_ALUout = ID_EX_rs - ID_EX_rt;  
				MUL: EX_ALUout = ID_EX_rs * ID_EX_rt;  
				DIV: EX_ALUout = ID_EX_rs / ID_EX_rt; 
 
				SLL: EX_ALUout = ID_EX_rt << ID_EX_IR[10:6];  //bits from 10 to 6 are shift amount (shamt) bits.
				SRL: EX_ALUout = ID_EX_rt >> ID_EX_IR[10:6];  
				SRA: EX_ALUout = ID_EX_rt >>> ID_EX_IR[10:6];

				SLLV: EX_ALUout = ID_EX_rt << ID_EX_rs;  
				SRLV: EX_ALUout = ID_EX_rt >> ID_EX_rs;  
				SRAV: EX_ALUout = ID_EX_rt >>> ID_EX_rs;
  
				AND: EX_ALUout = ID_EX_rs & ID_EX_rt;  
				OR: EX_ALUout = ID_EX_rs | ID_EX_rt;  
				default: EX_ALUout = 32'bx;
			endcase
		end
		RM_type: begin
			case(ID_EX_IR[31:26])
				ADDI: EX_ALUout = ID_EX_rs + ID_EX_imm;
				SUBI: EX_ALUout = ID_EX_rs - ID_EX_imm;	
				SLI: EX_ALUout = ID_EX_rs << ID_EX_imm;
				SRI: EX_ALUout = ID_EX_rs >> ID_EX_imm;
				default: EX_ALUout = 32'bx;
			endcase
		end

		store_type, load_type: begin
			EX_ALUout = ID_EX_rs + ID_EX_imm; // The new address is the output of the ALU
		end
		branch_type: begin
			
			EX_ALUout = ID_EX_PC_plus + ID_EX_imm;

				case(ID_EX_IR[31:26])
					BEQZ: begin
						if(ID_EX_rs == ID_EX_rt) begin
							EX_branch_flag = 1'b1;
						end else begin
							EX_branch_flag = 1'b0;
						end
					end
					BNEQZ: begin
						if(ID_EX_rs != ID_EX_rt) begin
							EX_branch_flag = 1'b1;
						end else begin
							EX_branch_flag = 1'b0;
						end
					end
					default: EX_branch_flag = 1'b0;
				endcase
		end
			
		jump_type: begin
			EX_jump_addr = {ID_EX_PC_plus[9:6], ID_EX_IR[25:0], 2'b00};
			EX_jump_flag = 1'b1;
		end

	default: EX_ALUout = 32'b0;

	endcase

end

endmodule

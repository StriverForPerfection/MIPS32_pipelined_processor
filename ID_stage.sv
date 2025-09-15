module ID(
	input [31:0] IF_ID_IR,
	input [9:0] IF_ID_PC_plus,
	input [31:0] [31:0] RegBank ,
	
		//Data forwarder and hazard controller flags
	
	input forward_rs_sel, forward_rt_sel,
	input flush_flag, load_use_forward_flag,
	input [31:0] EX_ALUout, MEM_LMD,
	input [31:0] EX_MEM_rt,
		//

	output reg[9:0] ID_PC_plus,
	output reg[2:0] ID_type,
	output reg[31:0] ID_IR,

	output reg[31:0] ID_rs,
	output reg[31:0] ID_rt,

	output reg[31:0] ID_imm);
	
	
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
	//parameter hlt_type = 3'b110;
	
	always_comb begin
	
	if (flush_flag)
		ID_type = RM_type; ////Shifting left the zeroth register by zero bits is the operation of the flush flag.
	else begin
		case(IF_ID_IR[31:26])	//assign ALU operation type according to the OPCode.
		
		6'b0:	ID_type = RR_type;
		ADDI, SUBI, SLI, SRI: ID_type = RM_type;
		SW: ID_type = store_type;
		LW: ID_type = load_type;
		BEQZ, BNEQZ: ID_type = branch_type;
		JMP: ID_type = jump_type;
		//HLT: ID_type = hlt_type;
		default: ID_type = 3'bxxx;
	endcase
	end



	//rs_register cases
	if (IF_ID_IR[25:21] == 5'b00000 || flush_flag) //If the value of the variable is zero, directly assign it and don't waste time.
            	ID_rs = 32'b0;

        else if(load_use_forward_flag && (IF_ID_IR[25:21] == EX_MEM_rt))//second part of the load_use data hazard.
									//Condition means: if REG rs is the destination of the LW instruction in the
									// MEM stage.
		ID_rs = MEM_LMD;
	else
           	ID_rs = forward_rs_sel? EX_ALUout : RegBank[IF_ID_IR[25:21]];


	//rt_register cases
	if (IF_ID_IR[20:16] == 5'b00000  || flush_flag) //If the value of the variable is zero, directly assign it and don't waste time.
		ID_rt = 32'b0;

	else if(load_use_forward_flag && (IF_ID_IR[20:16] == EX_MEM_rt)) //second part of the load_use data hazard.
									//Condition means: if REG rt is the destination of the LW instruction in the
									// MEM stage.
		ID_rt = MEM_LMD;
	else
		ID_rt = forward_rt_sel? EX_ALUout : RegBank[IF_ID_IR[20:16]];
	
	end


	assign ID_imm = flush_flag ? 32'b0 : {{16{IF_ID_IR[15]}}, IF_ID_IR[15:0]}; //sign extend the imm part of the instruction so as to be 
								     // ready if needed by the ALU.
	assign ID_PC_plus = IF_ID_PC_plus;
	assign ID_IR = IF_ID_IR;
	
endmodule
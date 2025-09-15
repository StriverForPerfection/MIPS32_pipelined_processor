module hazard_controller(input [31:0] ID_IR, EX_IR, EX_imm, ID_EX_rs, ID_EX_rt,
			input [2:0] ID_type, EX_type, MEM_type,
			input EX_branch_flag,
			 
			output reg flush_flag, load_use_forward_flag, stall_flag);


	// Encoding of the bits of OPCode of the instruction

	parameter ADD = 6'b000000;
	parameter SUB = 6'b000001;
	parameter MUL = 6'b000010;
	parameter DIV = 6'b000011;
	
	parameter ADDI = 6'b000100;
	parameter SUBI = 6'b000101;
	parameter SLL = 6'b000110;
	parameter SRL = 6'b000111;
	parameter SRA = 6'b001000;
	parameter SLI = 6'b001001;
	parameter SRI = 6'b001010;

	parameter LW = 6'b001011;
	parameter SW = 6'b001100;
	
	parameter BEQZ = 6'b001101;
	parameter BNEQZ = 6'b001110;

	parameter JMP = 6'b001111;
	
	parameter AND = 6'b010000;
	parameter OR = 6'b010001;
	
	//parameter HLT = 6'b111111;
	
	// Instruction type encoding
	parameter RR_type = 3'b000;
	parameter RM_type = 3'b001;
	parameter load_type = 3'b010;
	parameter store_type = 3'b011;
	parameter branch_type = 3'b100;
	parameter jump_type = 3'b101;
	//parameter hlt_type = 3'b110;

always_comb begin 

	if(EX_branch_flag)	begin	//branch-control-hazard control.//

		flush_flag = 1'b1;	// This is for the ID stage.
		stall_flag = 1'b0;	// This is for the IF stage, where the value of PC won't increase for one cycle.

	end else if( ((EX_type == load_type) && ((EX_IR[20:16] == ID_IR[20:16]) || (EX_IR[20:16] == ID_IR[25:21]))
 			&& (ID_type == RR_type) ) || ( (EX_type == load_type) && (EX_IR[20:16] == ID_IR[25:21]) 	
			&& (ID_type == RM_type) ) ) begin 	//Load-use hazard control, part 1.//

			//if the load destination of the EX stage is the same as the use destination of the ID_stage, then this is a load-use data hazard

		flush_flag = 1'b1;	// This is for the ID stage.
		stall_flag = 1'b1;	// This is for the IF stage, where the value of PC won't increase for one cycle.

	end else begin

		flush_flag = 1'b0;	// This is for the ID stage.
		stall_flag = 1'b0;	// This is for the IF stage, where the value of PC won't increase for one cycle.

	end
end


always_comb begin //Load-use hazard control, part 2.

	if((MEM_type == load_type) && (EX_type == RM_type) && (ID_EX_rs == 32'b0) && (ID_EX_rt == 32'b0)
	 	&& (EX_imm == 32'b0))	//i.e.: if the MEM stage has a load operation and the EX stage has a NOP, then this is most likely
					// a case when we are in the middle of a load-use hazard control action.
		load_use_forward_flag = 1'b1;
	else load_use_forward_flag = 1'b0;
end

endmodule

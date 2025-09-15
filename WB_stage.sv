module WB(
input [31:0] MEM_WB_LMD,
input        MEM_WB_branch_flag, reset,
input        MEM_WB_jump_flag,
input [2:0]  MEM_WB_type,
input [31:0] MEM_WB_ALUout,
input [31:0] MEM_WB_IR,
output reg [31:0] [31:0] RegBank );
	
	// Instruction type encoding
	parameter RR_type = 3'b000;
	parameter RM_type = 3'b001;
	parameter load_type = 3'b010;
	parameter store_type = 3'b011;
	parameter branch_type = 3'b100;
	parameter jump_type = 3'b101;
	parameter hlt_type = 3'b110;

always_comb begin
	if(reset) begin		// this is for the reset or initialization of the RegBank
		for (int i = 0; i < 32; i++) begin
			RegBank[i] = i;
		end
	end else if(~(MEM_WB_branch_flag | MEM_WB_jump_flag)) begin

		case(MEM_WB_type)

			RR_type: RegBank[MEM_WB_IR[15:11]] = MEM_WB_ALUout;
			RM_type: RegBank[MEM_WB_IR[20:16]] = MEM_WB_ALUout;
			load_type: RegBank[MEM_WB_IR[20:16]] = MEM_WB_LMD;
			default: RegBank = RegBank;

		endcase
	end

end

endmodule

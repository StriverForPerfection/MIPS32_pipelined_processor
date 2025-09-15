module MEM(	input [31:0] EX_MEM_ALUout,
		input [31:0] EX_MEM_rt,
		input EX_MEM_branch_flag,
		input EX_MEM_jump_flag, reset,
		input [2:0] EX_MEM_type,
		input [31:0] EX_MEM_IR,
		//input [4:0] EX_MEM_rd,

		output reg [31:0] MEM_LMD,
		output reg MEM_branch_flag,
		output reg MEM_jump_flag,
		output reg [2:0] MEM_type,
		output reg [31:0] MEM_ALUout,
		output reg [31:0] MEM_IR);

	//Constants declaration
	
	parameter RR_type = 3'b000;
	parameter RM_type = 3'b001;
	parameter load_type = 3'b010;
	parameter store_type = 3'b011;
	parameter branch_type = 3'b100;
	parameter jump_type = 3'b101;

	
	assign MEM_branch_flag = EX_MEM_branch_flag;
	assign MEM_jump_flag = EX_MEM_jump_flag;
	assign MEM_type = EX_MEM_type;
	assign MEM_IR = EX_MEM_IR;

	//Data memory, contrary to the instruction memory of the IF stage.
	reg [31:0] data_MEM_block [0 : 255];


always_comb begin

	MEM_LMD = 32'bx;
	MEM_ALUout = EX_MEM_ALUout;

	if(reset) begin		// this is for the reset or initialization of the RegBank
		for (int i = 0; i < 255; i++) begin	//This module was compiled with warnings till this for loop for initialization was addedd.

			data_MEM_block[i] = $random;
		end
		end else begin

			case(EX_MEM_type)
		
				RR_type, RM_type: MEM_ALUout = EX_MEM_ALUout;
				load_type: MEM_LMD = data_MEM_block[EX_MEM_ALUout];

				store_type: begin
					if (~EX_MEM_branch_flag && ~EX_MEM_jump_flag)
						data_MEM_block[EX_MEM_ALUout] = EX_MEM_rt;
				end

			default: MEM_LMD = 32'bx;

			endcase
		end
end
endmodule

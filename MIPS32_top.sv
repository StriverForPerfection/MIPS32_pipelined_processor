`include "IF_stage.sv"
`include "ID_stage.sv"
`include "EX_stage.sv"
`include "MEM_stage.sv"
`include "WB_stage.sv"
`include "Data_forwarder.sv"
`include "Hazard_controller.sv"

module MIPS32_processor(input clk, reset);


	reg [31:0] [31:0] RegBank ;	// Register bank: contains values the processor is currently working on.
	//RegBank[0] = 32'b0; 	// Hard-wired to zero.
	

	reg stall_flag, flush_flag;
	reg [31:0] MEM_LMD;		// Declared here to ensure correct variable size.
	reg [31:0] EX_MEM_rt;		// Has been moved here to avoid problems with port and variable types.
	


						////IF stage////



	//nets and regs of IF stage
	
	reg EX_branch_flag, EX_jump_flag; // branch and jump flags are outputted by the EX stage.
	reg [9:0] IF_PC_plus;
	reg [31:0] jump_addr, EX_ALUout;
 	reg [31:0] IF_IR; //IR is the register containing the current instruction being executed.


IF IF_stage(.clk(clk), .branch_flag(EX_branch_flag), .jump_flag(EX_jump_flag), .stall_flag(stall_flag), .reset(reset),
	.jump_addr(jump_addr), .EX_ALUout(EX_ALUout), .IF_IR(IF_IR), .IF_PC_plus(IF_PC_plus));
	
	//Pipeline regs between IF and ID 
	reg [31:0] IF_ID_IR;
	reg [9:0] IF_ID_PC_plus;

	always @(posedge clk) begin

		IF_ID_IR <= IF_IR;
		IF_ID_PC_plus <= IF_PC_plus;

	end

 

						////ID stage////

//output nets of the ID stage

wire[9:0] ID_PC_plus;
wire[2:0] ID_type;
wire[31:0] ID_IR;

wire[31:0] ID_rs;
wire[31:0] ID_rt;
wire[31:0] ID_imm;

wire forward_rs_sel, forward_rt_sel, load_use_forward_flag;

ID ID_stage(	.IF_ID_IR(IF_ID_IR),
		.IF_ID_PC_plus(IF_ID_PC_plus),
		.RegBank(RegBank),
		.flush_flag(flush_flag),

		.forward_rs_sel(forward_rs_sel), .forward_rt_sel(forward_rt_sel),
		.load_use_forward_flag(load_use_forward_flag),
		.EX_ALUout(EX_ALUout), .MEM_LMD(MEM_LMD),
		.EX_MEM_rt(EX_MEM_rt),

		.ID_PC_plus(ID_PC_plus),
		.ID_type(ID_type),
		.ID_IR(ID_IR),

		.ID_rs(ID_rs),
		.ID_rt(ID_rt),
		.ID_imm(ID_imm));

//Pipeline regs between ID and EX
reg[9:0] ID_EX_PC_plus;
reg[2:0] ID_EX_type;
reg[31:0] ID_EX_IR;

reg[31:0] ID_EX_rs;
reg[31:0] ID_EX_rt;

reg[31:0] ID_EX_imm;

always @(posedge clk) begin

	ID_EX_PC_plus <= ID_PC_plus;
 	ID_EX_type <= ID_type;
 	ID_EX_IR <= ID_IR;

 	ID_EX_rs <= ID_rs;
 	ID_EX_rt <= ID_rt;
 	ID_EX_imm <= ID_imm;

end


							////EX stage////

//output nets of the EX stage
//wire [31:0] EX_ALUout; //already declared before
wire EX_cond;
wire [31:0] EX_rt;
wire [31:0] EX_jump_addr;
wire [2:0] EX_type;
reg EX_MEM_branch_flag;
reg EX_MEM_jump_flag;
wire [31:0] EX_IR, EX_imm;
wire [4:0] EX_rd;

EX EX_stage( 	//inputs to this stage are the regs of the previous pipeline stage.
	.ID_EX_PC_plus(ID_EX_PC_plus),
	.ID_EX_type(ID_EX_type),
	.ID_EX_IR(ID_EX_IR),

	.ID_EX_rs(ID_EX_rs),
	.ID_EX_rt(ID_EX_rt),
	.ID_EX_imm(ID_EX_imm),

	.EX_ALUout(EX_ALUout),
	.EX_rt(EX_rt),
	.EX_jump_addr(EX_jump_addr),
	.EX_branch_flag(EX_branch_flag),
	.EX_jump_flag(EX_jump_flag),
	.EX_type(EX_type),
	.EX_IR(EX_IR),
	.EX_imm(EX_imm));


// Pipeline regs declaration between EX and MEM


//reg [31:0] EX_MEM_ALUout;  //already declared as an input for the IF stage

reg [31:0] EX_MEM_ALUout;
//reg EX_MEM_branch_flag;	//already declared as an input for the IF stage
//reg EX_MEM_jump_flag;		//already declared as an input for the IF stage
reg [2:0] EX_MEM_type;
reg [31:0] EX_MEM_IR;

always @ (posedge clk) begin

EX_MEM_ALUout <= EX_ALUout;
EX_MEM_rt <= EX_rt;
EX_MEM_branch_flag <= EX_branch_flag;
EX_MEM_jump_flag <= EX_jump_flag;
EX_MEM_type <= EX_type;
EX_MEM_IR <= EX_IR;

end


						//// MEM stage////



//output nets of the MEM stage
//wire [31:0] 	MEM_LMD;	//Already declared as an input for the ID stage (for hazard control)
wire 		MEM_branch_flag;
wire 		MEM_jump_flag;
wire [2:0] 	MEM_type;
wire [31:0] 	MEM_ALUout;
wire [31:0] 	MEM_IR;

MEM MEM_stage( //inputs to this stage are the regs of the previous pipeline stage.
	 .EX_MEM_ALUout(EX_MEM_ALUout),
	 .EX_MEM_rt(EX_MEM_rt),
	 .EX_MEM_branch_flag(EX_MEM_branch_flag),
	 .EX_MEM_jump_flag(EX_MEM_jump_flag),
	 .EX_MEM_type(EX_MEM_type),
	 .EX_MEM_IR(EX_MEM_IR),

	 .MEM_LMD(MEM_LMD),
	 .MEM_branch_flag(MEM_branch_flag),
	 .MEM_jump_flag(MEM_jump_flag),
	 .MEM_type(MEM_type),
	 .MEM_ALUout(MEM_ALUout), .reset(reset),
	 .MEM_IR(MEM_IR));

// MEM_WB pipeline regs

reg [31:0] MEM_WB_LMD;
reg        MEM_WB_branch_flag;
reg        MEM_WB_jump_flag;
reg [2:0]  MEM_WB_type;
reg [31:0] MEM_WB_ALUout;
reg [31:0] MEM_WB_IR;

always @ (posedge clk) begin
    MEM_WB_LMD <= 		MEM_LMD;
    MEM_WB_branch_flag <= 	MEM_branch_flag;
    MEM_WB_jump_flag <= 	MEM_jump_flag;
    MEM_WB_type <= 		MEM_type;
    MEM_WB_ALUout <= 		MEM_ALUout;
    MEM_WB_IR <= 		MEM_IR;
end


						////WB stage////


WB WB_stage(
.MEM_WB_LMD(MEM_WB_LMD),
.MEM_WB_branch_flag(MEM_WB_branch_flag),
.MEM_WB_jump_flag(MEM_WB_jump_flag), .reset(reset),
.MEM_WB_type(MEM_WB_type),
.MEM_WB_ALUout(MEM_WB_ALUout),
.MEM_WB_IR(MEM_WB_IR),

.RegBank(RegBank));


						////Data forwarder////

			//Output regs declaration for the data_forwarder.

data_forwarder dandy(	.ID_IR(ID_IR), .EX_IR(EX_IR), .load_use_forward_flag(load_use_forward_flag),
			.ID_type(ID_type), .EX_type(EX_type),
			.forward_rs_sel(forward_rs_sel), .forward_rt_sel(forward_rt_sel));


						////Hazard controller////

//reg flush_flag, load_use_forward_flag;	//Output regs declaration for the hazard_controller.


hazard_controller henry(
.ID_IR (ID_IR),
.EX_IR (EX_IR),
.EX_imm (EX_imm),
.ID_type (ID_type),
.EX_type (EX_type),
.MEM_type (MEM_type),
.EX_branch_flag (EX_branch_flag),
.ID_EX_rs(ID_EX_rs), 
.ID_EX_rt(ID_EX_rt),

//outputs
.flush_flag (flush_flag),
.load_use_forward_flag (load_use_forward_flag),
.stall_flag(stall_flag));

endmodule

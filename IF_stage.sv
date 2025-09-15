module IF(input clk, reset, branch_flag, jump_flag, stall_flag,
	input [31:0] jump_addr, EX_ALUout,
 	output [31:0] IF_IR,
	output [9:0] IF_PC_plus);

reg [9:0] PC, PC_plus;  	//Process counter 
reg [31:0] IR_Mem [0:255];	// The memory block containing all the instruction registers (IRs) that shall be executed.


always @ (posedge clk) begin
	PC <= PC_plus;
end

		assign PC_plus = 	reset ? 10'b0 :	// If there's a reset signal. let PC equal zero.
			branch_flag 	? EX_ALUout[9:0] + 1: 		// If there's a branch condition (which is determined in the EX stage),
			jump_flag 	? jump_addr[9:0] + 1: 		// the next address to the PC will be the address calculated by the ALU
			stall_flag 	? PC: PC + 1;	// If there's a stall signal, leave the value of PC as it is (for load-use data hazard).
			



assign IF_IR = stall_flag ? IR_Mem[PC-1]: IR_Mem[PC];	// The instruction resulting from the IF stage is the instruction stored at the position
				// PC of the IR.
assign IF_PC_plus = stall_flag ? PC_plus - 1 : PC_plus;

endmodule

module data_forwarder(	input [31:0] ID_IR, EX_IR,
			input [2:0] ID_type, EX_type,
			input load_use_forward_flag,
			output reg forward_rs_sel, forward_rt_sel);	//This module handles Read-after-write (RAW) hazards. WORKS!!

// Instruction type encoding
	parameter RR_type = 3'b000;
	parameter RM_type = 3'b001;
	parameter load_type = 3'b010;
	parameter store_type = 3'b011;
	parameter branch_type = 3'b100;
	parameter jump_type = 3'b101;
	parameter hlt_type = 3'b110;

always_comb begin
	
	forward_rs_sel = 1'b0;
	forward_rt_sel = 1'b0;	

	case(ID_type)
		RR_type: begin
			case(EX_type)
				RR_type: begin
					if((EX_IR[15:11] == ID_IR[20:16]) && ~load_use_forward_flag) //If dest_addr of the following stage
						forward_rt_sel = 1'b1; // equals the source_addr of the prev stage
									// We do this for all other cases.

					if((EX_IR[15:11] == ID_IR[25:21]) && ~load_use_forward_flag)
						forward_rs_sel = 1'b1;
				end
				RM_type, load_type: begin
					if((EX_IR[20:16] == ID_IR[20:16]) && ~load_use_forward_flag)
						forward_rt_sel = 1'b1;

					if((EX_IR[20:16] == ID_IR[25:21]) && ~load_use_forward_flag)
						forward_rs_sel = 1'b1;
				end
				default: begin
					forward_rs_sel = 1'b0;
					forward_rt_sel = 1'b0;	
				end
			endcase
		end

		RM_type, load_type: begin
			case(EX_type)
				RR_type: begin
					if((EX_IR[15:11] == ID_IR[25:21]) && ~load_use_forward_flag)
						forward_rs_sel = 1'b1;
				end
				RM_type, load_type: begin
					if((EX_IR[20:16] == ID_IR[25:21]) && ~load_use_forward_flag)
						forward_rs_sel = 1'b1;

				end
				default: begin
					forward_rs_sel = 1'b0;
					forward_rt_sel = 1'b0;
				end	
			endcase
		end

		default: begin 
			forward_rs_sel = 1'b0;
			forward_rt_sel = 1'b0;	
		end
	endcase


end
	

endmodule

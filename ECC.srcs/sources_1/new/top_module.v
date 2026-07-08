`timescale 1ns / 1ps
module top_module(
    input clk,
    input wr_en,rd_en,
    input [7:0]addr,
    input [32:1]d_in_encoder,
    input single_bit_error,
    input double_bit_error,
    input [5:0]pos1,
    input [5:0]pos2,

    output [32:1]d_out_decoder,
    output single_bit_flag,
    output double_bit_flag,
    output [6:1]syndrome   //error code(position)
    );
wire [39:1]d_out_encoder;
wire [39:1]d_out_memory;
wire [39:1]d_out_fault_injector;

encoder encoder_inst(.d(d_in_encoder),.d_out(d_out_encoder));
memory memory_inst(.clk(clk),.wr_en(wr_en),.rd_en(rd_en),.addr(addr),.d_in(d_out_encoder),.d_out(d_out_memory));
fault_injector fault_injector_inst(.d_in(d_out_memory),.d_out(d_out_fault_injector),.single_bit_error(single_bit_error),.double_bit_error(double_bit_error),.pos1(pos1),.pos2(pos2));
decoder decoder_inst(.d_in(d_out_fault_injector),.d_out(d_out_decoder),.single_bit_flag(single_bit_flag),.double_bit_flag(double_bit_flag),.syndrome(syndrome));

endmodule

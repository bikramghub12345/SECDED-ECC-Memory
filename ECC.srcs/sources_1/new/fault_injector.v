`timescale 1ns / 1ps
module fault_injector(
    input [39:1]d_in,
    input single_bit_error,
    input double_bit_error,
    input [5:0]pos1, //position in binary
    input [5:0]pos2, //position in binary
    output reg [39:1]d_out
    );

always@* begin
    d_out = d_in;
    if(single_bit_error)
        d_out = d_in ^ (39'b1 << pos1);
    else if(double_bit_error)
        d_out = d_in ^ (39'b1 << pos1)^(39'b1<<pos2);
end

endmodule
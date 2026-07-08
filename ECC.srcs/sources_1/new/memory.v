`timescale 1ns / 1ps
module memory(
    input clk,
    input wr_en,
    input rd_en,
    input [7:0]addr,
    input [39:1]d_in,
    output reg [39:1]d_out  
    );

reg [39:1]mem[0:255];

always@(posedge clk) begin
    if(wr_en) begin
        mem[addr]<=d_in;
    end
    if(rd_en) begin
        d_out<=mem[addr];  //output but delayed by one clock cycle
    end
end
endmodule

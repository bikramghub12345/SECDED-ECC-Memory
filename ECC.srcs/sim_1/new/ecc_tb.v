`timescale 1ns / 1ps
module top_tb;

reg clk;
reg wr_en, rd_en;
reg [7:0] addr;
reg [32:1] d_in_encoder;
reg single_bit_error, double_bit_error;
reg [5:0] pos1, pos2;

wire [32:1] d_out_decoder;
wire single_bit_flag, double_bit_flag;
wire [6:1] syndrome;

top_module dut(
    .clk(clk),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .addr(addr),
    .d_in_encoder(d_in_encoder),
    .single_bit_error(single_bit_error),
    .double_bit_error(double_bit_error),
    .pos1(pos1),
    .pos2(pos2),
    .d_out_decoder(d_out_decoder),
    .single_bit_flag(single_bit_flag),
    .double_bit_flag(double_bit_flag),
    .syndrome(syndrome)
);

// clock: 10ns period
always #5 clk = ~clk;

initial begin
    clk = 0;
    wr_en = 0; rd_en = 0;
    addr = 0;
    d_in_encoder = 0;
    single_bit_error = 0; double_bit_error = 0;
    pos1 = 0; pos2 = 0;

    //Test 1: write then read, without fault
    @(negedge clk);
    addr = 8'd0;
    d_in_encoder = 32'hA5A5A5A5;
    wr_en = 1;
    
    @(negedge clk);           // write happens on coming posedge
    wr_en = 0;
    rd_en = 1;
    @(negedge clk);
    $display("T1 no-fault: data_out=%h single=%b double=%b syndrome=%d",
              d_out_decoder, single_bit_flag, double_bit_flag, syndrome);
    rd_en = 0;

    //Test 2: single-bit fault injection
    @(negedge clk);
    addr = 8'd0;
    rd_en = 1;
    single_bit_error = 1;
    pos1 = 6'd38;              // flip codeword bit at position 38
    
    @(negedge clk);
    $display("T2 single-fault pos=%0d: data_out=%h single=%b double=%b syndrome=%d",
              pos1, d_out_decoder, single_bit_flag, double_bit_flag, syndrome);
    rd_en = 0;
    single_bit_error = 0;

    //Test 3: double-bit fault injection
    @(negedge clk);
    addr = 8'd0;
    rd_en = 1;
    double_bit_error = 1;
    pos1 = 6'd38;
    pos2 = 6'd37;

    @(negedge clk);
    $display("T3 double-fault pos=%0d,%0d: data_out=%h single=%b double=%b syndrome=%d",
              pos1, pos2, d_out_decoder, single_bit_flag, double_bit_flag, syndrome);
    rd_en = 0;
    double_bit_error = 0;
    #20;
    $finish;
end

endmodule
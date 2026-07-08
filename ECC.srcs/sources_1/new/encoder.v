`timescale 1ns / 1ps
module encoder(
    input [32:1]d,  //data
    
    output reg [39:1]d_out
    );
reg [6:0]parity;

always@* begin
    parity[1]=d[1]^d[2]^d[4]^d[5]^d[7]^d[9]^d[11]^d[12]^d[14]^d[16]^d[18]^d[20]^d[22]^d[24]^d[26]^d[27]^d[29]^d[31];
    parity[2]=d[1]^d[3]^d[4]^d[6]^d[7]^d[10]^d[11]^d[13]^d[14]^d[17]^d[18]^d[21]^d[22]^d[25]^d[26]^d[28]^d[29]^d[32];
    parity[3]=d[2]^d[3]^d[4]^d[8]^d[9]^d[10]^d[11]^d[15]^d[16]^d[17]^d[18]^d[23]^d[24]^d[25]^d[26]^d[30]^d[31]^d[32];
    
    parity[4]=d[5]^d[6]^d[7]^d[8]^d[9]^d[10]^d[11]^d[19]^d[20]^d[21]^d[22]^d[23]^d[24]^d[25]^d[26];
    parity[5]=d[12]^d[13]^d[14]^d[15]^d[16]^d[17]^d[18]^d[19]^d[20]^d[21]^d[22]^d[23]^d[24]^d[25]^d[26];
    parity[6]=d[27]^d[28]^d[29]^d[30]^d[31]^d[32];
    parity[0] = (^d)^parity[1]^parity[2]^parity[3]^parity[4]^parity[5]^parity[6]; //xor of all bits
    d_out = {d,parity};
end
endmodule

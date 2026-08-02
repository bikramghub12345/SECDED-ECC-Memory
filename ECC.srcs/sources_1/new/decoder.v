`timescale 1ns / 1ps
module decoder(
    input [39:1]d_in,
    output reg [32:1]d_out,

    // for single or double bit errors, each time some wrong data is read, it gets corrected as it is read out,
    // but we don't need to write back the corrected data to memory(not required)
    //flags
    output reg single_bit_flag,
    output reg double_bit_flag,
    output reg [6:1]syndrome //error code(position)
    );

// [39:8]=data, [7:1]=parity[6:0], d_in[1]=parity[0]=overall parity
wire [6:0]parity=d_in[7:1];
wire [32:1]d=d_in[39:8];

wire overall_xor=^d_in;

    always@* begin
        //find the location of error bit in codeword(grid)
        //since we are having 32bits data+ 7 parity bits, therefore to represent any bit location we need 6 bits. And the syndrome bit is just like binary searching each bit out of 6bits
        syndrome[1]=parity[1]^d[1]^d[2]^d[4]^d[5]^d[7]^d[9]^d[11]^d[12]^d[14]^d[16]^d[18]^d[20]^d[22]^d[24]^d[26]^d[27]^d[29]^d[31]; //xoring all the data+parity_bits which have value '1'  at first bit in their binary location value
        syndrome[2]=parity[2]^d[1]^d[3]^d[4]^d[6]^d[7]^d[10]^d[11]^d[13]^d[14]^d[17]^d[18]^d[21]^d[22]^d[25]^d[26]^d[28]^d[29]^d[32];
        syndrome[3]=parity[3]^d[2]^d[3]^d[4]^d[8]^d[9]^d[10]^d[11]^d[15]^d[16]^d[17]^d[18]^d[23]^d[24]^d[25]^d[26]^d[30]^d[31]^d[32];
        syndrome[4]=parity[4]^d[5]^d[6]^d[7]^d[8]^d[9]^d[10]^d[11]^d[19]^d[20]^d[21]^d[22]^d[23]^d[24]^d[25]^d[26];
        syndrome[5]=parity[5]^d[12]^d[13]^d[14]^d[15]^d[16]^d[17]^d[18]^d[19]^d[20]^d[21]^d[22]^d[23]^d[24]^d[25]^d[26];
        syndrome[6]=parity[6]^d[27]^d[28]^d[29]^d[30]^d[31]^d[32];

//SECDED 
        d_out=d;
        //correction at position 'syndrome' in 2d grid(it could be a parity bit or data bit)
        case(syndrome)
            //we don't need to correct the parity bits

            3: d_out[1]=~d[1];

            5: d_out[2]=~d[2];
            6: d_out[3]=~d[3];
            7: d_out[4]=~d[4];

            9: d_out[5]=~d[5];
            10: d_out[6]=~d[6];
            11: d_out[7]=~d[7];
            12: d_out[8]=~d[8];
            13: d_out[9]=~d[9];
            14: d_out[10]=~d[10];
            15: d_out[11]=~d[11];

            17: d_out[12]=~d[12];
            18: d_out[13]=~d[13];
            19: d_out[14]=~d[14];
            20: d_out[15]=~d[15];
            21: d_out[16]=~d[16];
            22: d_out[17]=~d[17];
            23: d_out[18]=~d[18];
            24: d_out[19]=~d[19];
            25: d_out[20]=~d[20];
            26: d_out[21]=~d[21];
            27: d_out[22]=~d[22];
            28: d_out[23]=~d[23];
            29: d_out[24]=~d[24];
            30: d_out[25]=~d[25];
            31: d_out[26]=~d[26];

            33: d_out[27]=~d[27];
            34: d_out[28]=~d[28];
            35: d_out[29]=~d[29];
            36: d_out[30]=~d[30];
            37: d_out[31]=~d[31];
            38: d_out[32]=~d[32];
        endcase


        //flags
        //overall_xor=the overall parity after at decoding
        if(syndrome==0 && overall_xor == 0)begin   // syndrome=0 and overall parity is 0
            single_bit_flag=0;
            double_bit_flag=0;
        end
        else if(syndrome==0 && overall_xor == 1)begin   // single bit error in parity[0] bit itself
            single_bit_flag=1;
            double_bit_flag=0;
        end
        else if(overall_xor == 1)begin   //syndrome != 0 and odd number of ones, (xoring all parity+data bits)
            single_bit_flag=1;
            double_bit_flag=0;
        end
        else begin                            // syndrome != 0 and even number of ones
            single_bit_flag=0;
            double_bit_flag=1;
        end
    end

endmodule

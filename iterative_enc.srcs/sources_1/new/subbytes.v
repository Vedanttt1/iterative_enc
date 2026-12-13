module subbytes(
    input  [127:0] state_in,
    output [127:0] state_out
);

    sbox s0 (.a(state_in[127:120]), .c(state_out[127:120]));
    sbox s1 (.a(state_in[119:112]), .c(state_out[119:112]));
    sbox s2 (.a(state_in[111:104]), .c(state_out[111:104]));
    sbox s3 (.a(state_in[103:96]),  .c(state_out[103:96]));

    sbox s4 (.a(state_in[95:88]),   .c(state_out[95:88]));
    sbox s5 (.a(state_in[87:80]),   .c(state_out[87:80]));
    sbox s6 (.a(state_in[79:72]),   .c(state_out[79:72]));
    sbox s7 (.a(state_in[71:64]),   .c(state_out[71:64]));

    sbox s8 (.a(state_in[63:56]),   .c(state_out[63:56]));
    sbox s9 (.a(state_in[55:48]),   .c(state_out[55:48]));
    sbox s10(.a(state_in[47:40]),   .c(state_out[47:40]));
    sbox s11(.a(state_in[39:32]),   .c(state_out[39:32]));

    sbox s12(.a(state_in[31:24]),   .c(state_out[31:24]));
    sbox s13(.a(state_in[23:16]),   .c(state_out[23:16]));
    sbox s14(.a(state_in[15:8]),    .c(state_out[15:8]));
    sbox s15(.a(state_in[7:0]),     .c(state_out[7:0]));

endmodule
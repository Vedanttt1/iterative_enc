module aes_round (
    input  [127:0] state_in,
    input  [127:0] round_key,
    input          final_round,

    output [127:0] state_out
);

    wire [127:0] subbytes_out;
    wire [127:0] shiftrows_out;
    wire [127:0] mixcolumn_out;
    wire [127:0] round_state;


    // ==========================================
    // 1. SubBytes
    // ==========================================

    subbytes u_subbytes (
        .state_in  (state_in),
        .state_out (subbytes_out)
    );


    // ==========================================
    // 2. ShiftRows
    // ==========================================

    shiftrows u_shiftrows (
        .state_in  (subbytes_out),
        .state_out (shiftrows_out)
    );


    // ==========================================
    // 3. MixColumns
    // Skip during final round
    // ==========================================

    mixcolumn u_mixcolumn (
        .in  (shiftrows_out),
        .out (mixcolumn_out)
    );


    // Select whether MixColumns is used
    assign round_state = final_round ?
                         shiftrows_out :
                         mixcolumn_out;


    // ==========================================
    // 4. AddRoundKey
    // ==========================================

    addroundkey u_addroundkey (
        .state_in  (round_state),
        .round_key (round_key),
        .state_out (state_out)
    );

endmodule
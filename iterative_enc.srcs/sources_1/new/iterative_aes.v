module iterative_aes (
    input  wire         clk,
    input  wire         reset,
    input  wire         start,

    input  wire [127:0] plaintext,
    input  wire [127:0] key,

    output reg  [127:0] ciphertext,
    output reg          done,
    output reg          busy
);

    // --------------------------------
    // Registers
    // --------------------------------

    reg [127:0] state_reg;

    reg [3:0] round;


    // --------------------------------
    // Key Expansion
    // --------------------------------

    wire [1407:0] all_round_keys;

    keyexpansion u_keyexpansion (
        .key        (key),
        .round_keys (all_round_keys)
    );


    // --------------------------------
    // Selected Round Key
    // --------------------------------

    reg [127:0] round_key;

    always @(*) begin

        case (round)

            4'd0:
                round_key = all_round_keys[1407 -: 128];

            4'd1:
                round_key = all_round_keys[1279 -: 128];

            4'd2:
                round_key = all_round_keys[1151 -: 128];

            4'd3:
                round_key = all_round_keys[1023 -: 128];

            4'd4:
                round_key = all_round_keys[895 -: 128];

            4'd5:
                round_key = all_round_keys[767 -: 128];

            4'd6:
                round_key = all_round_keys[639 -: 128];

            4'd7:
                round_key = all_round_keys[511 -: 128];

            4'd8:
                round_key = all_round_keys[383 -: 128];

            4'd9:
                round_key = all_round_keys[255 -: 128];

            4'd10:
                round_key = all_round_keys[127 -: 128];

            default:
                round_key = 128'b0;

        endcase

    end


    // --------------------------------
    // AES Round
    // --------------------------------

    wire [127:0] round_output;

    wire final_round;

    // Round 10 does not use MixColumns
    assign final_round = (round == 4'd10);


    aes_round u_aes_round (
        .state_in   (state_reg),
        .round_key  (round_key),
        .final_round(final_round),
        .state_out  (round_output)
    );


    // --------------------------------
    // FSM States
    // --------------------------------

    parameter IDLE  = 2'b00;
    parameter INIT  = 2'b01;
    parameter ROUND = 2'b10;
    parameter DONE  = 2'b11;

    reg [1:0] current_state;


    // --------------------------------
    // Sequential Controller
    // --------------------------------

    always @(posedge clk) begin

        if (reset) begin

            state_reg      <= 128'b0;
            round          <= 4'b0;
            ciphertext     <= 128'b0;

            done           <= 1'b0;
            busy           <= 1'b0;

            current_state  <= IDLE;

        end

        else begin

            case (current_state)

                // ==============================
                // IDLE
                // ==============================

                IDLE: begin

                    done <= 1'b0;
                    busy <= 1'b0;

                    if (start) begin

                        // Load plaintext
                        state_reg <= plaintext;

                        // Start with Round 0 key
                        round <= 4'd0;

                        busy <= 1'b1;

                        current_state <= INIT;

                    end

                end


                // ==============================
                // INITIAL ADD ROUND KEY
                // ==============================

                INIT: begin

                    // State = Plaintext XOR Round Key 0
                    state_reg <= state_reg ^ round_key;

                    // Next = AES Round 1
                    round <= 4'd1;

                    current_state <= ROUND;

                end


                // ==============================
                // AES ROUNDS 1-10
                // ==============================

                ROUND: begin

                    // Store result of current AES round
                    state_reg <= round_output;

                    if (round == 4'd10) begin

                        // Round 10 completed
                        current_state <= DONE;

                    end

                    else begin

                        // Go to next round
                        round <= round + 1'b1;

                    end

                end


                // ==============================
                // DONE
                // ==============================

                DONE: begin

                    // Final AES result
                    ciphertext <= state_reg;

                    done <= 1'b1;
                    busy <= 1'b0;

                    current_state <= IDLE;

                end


                // ==============================
                // DEFAULT
                // ==============================

                default: begin

                    current_state <= IDLE;

                end

            endcase

        end

    end

endmodule
`timescale 1ns / 1ps

module rv_buffer #(
    parameter int WIDTH = 32
) ( 
    input logic clk,
    input logic rst_n, // active low sync reset

    // input (producer) handshake
    input logic in_valid,
    output logic in_ready,
    input logic [WIDTH-1:0] in_data,

    // output (consumer) handshake
    output logic out_valid,
    output logic [WIDTH-1:0] out_data,
    input logic out_ready

);

    logic [WIDTH-1:0] data_q; // 32 bit stored information
    logic full_q; // 1 bit buffer fullness information

    logic in_fire;
    logic out_fire;

    assign in_fire = in_valid && in_ready;
    assign out_fire = out_valid && out_ready;

    assign in_ready = ~full_q;
    assign out_valid = full_q;
    assign out_data = data_q;

    /*
    full_q  buffer  in_ready    out_valid
    0       0       1           0
    1       1       0           1
    */

    always_ff @(posedge clk) begin 
        if(!rst_n) begin
            full_q <= 1'b0;
            data_q <= '0;
        end else begin
            // buffer state transition
            unique case ({in_fire, out_fire})
                2'b10: full_q <= 1'b1; // accepted new data
                2'b01: full_q <= 1'b0; // consumed stored data
                default: full_q <= full_q;  // hold (00 or impossible 11)
            endcase

            // capture payload only when accepting a transaction
            if (in_fire) begin
                data_q <= in_data;
            end
        end
    end

endmodule

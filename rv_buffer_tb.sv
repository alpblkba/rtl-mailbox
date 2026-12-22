`timescale 1ns / 1ps

module rv_buffer_tb;
    localparam int WIDTH = 32;

    logic clk;
    logic rst_n;

    logic in_valid;
    logic in_ready;
    logic [WIDTH:1-0] in_data;

    logic [WIDTH:1-0] out_data;
    logic out_ready;
    logic out_valid;


rv_buffer #(.WIDTH(WIDTH)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .in_valid(in_valid),
    .in_ready(in_ready),
    .in_data(in_data),
    .out_data(out_data),
    .out_valid(out_valid),
    .out_ready(out_ready)

);

initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
end

initial begin
    rst_n = 1'b0;
    in_valid = 1'b0;
    in_data = '0;
    out_ready = 1'b0;

    @(posedge clk);
    @(negedge clk);
    rst_n = 1'b1;

    assert (out_valid == 1'b0)
        else $fatal(1, "buffer must be empty after reset");
    
    assert (in_ready == 1'b1)
        else $fatal(1, "buffer must be ready after reset");

    assert (out_data == '0)
        else $fatal(1, "data register must be zero after reset");

    $display("reset test passed");

    out_ready = 1'b0;
    in_valid = 1'b1;
    in_data = 32'hDEADBEEF;

    @(posedge clk);
    @(negedge clk);

    assert (out_valid == 1'b1)
        else $fatal(1, "buffer must contain valid data");

    assert (in_ready == 1'b0)
        else $fatal(1, "full buffer must not accept new data");

    assert (out_data == 32'hDEADBEEF)
        else $fatal(1, "stored data does not match input");

    in_valid = 1'b0;

    $display("write test passed");

    in_valid = 1'b1;
    in_data = 32'hCAFEBABE;
    out_ready = 1'b0;

    repeat (3) begin
        @(posedge clk);
        @(negedge clk);
        assert (out_valid == 1'b1)
            else $fatal(1, "buffer must contain valid data");

        assert (in_ready == 1'b0)
            else $fatal(1, "full buffer must not accept new data");

        // in_fire = in_valid && in_ready; // 0
        assert (out_data == 32'hDEADBEEF)
            else $fatal(1, "stored data does not match input");


    end
    $display("backpressure test passed");

    //read
    out_ready = 1'b1;
    @(posedge clk);
    @(negedge clk);

    assert (out_valid == 1'b0)
        else $fatal(1, "buffer must be empty after read");

    assert (in_ready == 1'b1)
        else $fatal(1, "full buffer must not accept new data");
    
    $display("read test passed");

    //refill
    out_ready = 1'b0;

    @(posedge clk);
    @(negedge clk);

    assert (out_valid == 1'b1)
        else $fatal(1, "buffer must be full after refill");

    assert (in_ready == 1'b0);
        else $fatal(1, "refilled buffer must not accept new data");

    assert (out_data == 32'hCAFEBABE)
        else $fatal(1, "refilled data does not match input");

    $display("refill test passed");

    in_valid = 1'b0;
    out_ready = 1'b1; //CAFEBABE consumed

    repeat (3) begin
        @(posedge clk);
        @(negedge clk);

        assert (in_ready == 1'b1)
            else $fatal(1, "empty buffer must not accept new data");

        assert (out_valid == 1'b0)
            else $fatal(1, "empty buffer must not present valid datay");

        assert (out_data == 32'hCAFEBABE)
            else $fatal(1, "stored data changed unexpectedly");
        end

    $display("empty buffer read test passed");
    $finish;


end
endmodule

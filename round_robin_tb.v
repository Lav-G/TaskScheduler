`timescale 1ns/1ps

module round_robin_tb;

    reg clk, reset, enable;
    reg [3:0] valid;
    wire [1:0] selected_slot;
    wire selection_valid, quantum_expired;

    round_robin_scheduler #(.QUANTUM(4)) uut (
        .clk(clk), .reset(reset), .enable(enable),
        .valid(valid),
        .selected_slot(selected_slot),
        .selection_valid(selection_valid),
        .quantum_expired(quantum_expired)
    );

    always #5 clk = ~clk;

    initial begin
        clk=0; reset=1; enable=0; valid=4'b1111;
        #10 reset=0; enable=1;

        #100;

        valid=4'b1011;
        #80;

        enable=0;
        #10;
        $finish;
    end
endmodule
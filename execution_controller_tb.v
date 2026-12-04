`timescale 1ns/1ps

module execution_controller_tb;

    reg clk, reset, start;
    reg [7:0] execution_time;

    wire busy, task_done;
    wire [7:0] remaining_cycles;

    execution_controller uut (
        .clk(clk), .reset(reset), .start(start),
        .execution_time(execution_time),
        .busy(busy), .task_done(task_done),
        .remaining_cycles(remaining_cycles)
    );

    always #5 clk=~clk;

    initial begin
        clk=0; reset=1; start=0; execution_time=5;

        #10 reset=0;

        start=1; #10;
        start=0;

        wait(task_done);   // task_done is a 1-cycle pulse
        $display("Task done=%b at %0t", task_done, $time);
        #10;

        $finish;
    end
endmodule
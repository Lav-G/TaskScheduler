`timescale 1ns/1ps

module performance_monitor_tb;

    reg clk, reset;
    reg task_completed, deadline_missed, task_waiting, scheduler_selected;

    wire [15:0] completed_count, deadline_miss_count, selection_count;
    wire [31:0] waiting_cycle_count;

    performance_monitor uut (
        .clk(clk), .reset(reset),
        .task_completed(task_completed),
        .deadline_missed(deadline_missed),
        .task_waiting({2'b00, task_waiting}),
        .scheduler_selected(scheduler_selected),
        .completed_count(completed_count),
        .deadline_miss_count(deadline_miss_count),
        .waiting_cycle_count(waiting_cycle_count),
        .selection_count(selection_count)
    );

    always #5 clk=~clk;

    initial begin
        clk=0; reset=1;
        task_completed=0; deadline_missed=0;
        task_waiting=0; scheduler_selected=0;

        #10 reset=0;

        task_waiting=1; scheduler_selected=1; #20;
        task_waiting=0; scheduler_selected=0;
        task_completed=1; #10;
        task_completed=0;
        deadline_missed=1; #10;
        deadline_missed=0;

        $display("Completed=%0d", completed_count);
        $display("Deadline misses=%0d", deadline_miss_count);
        $display("Waiting cycles=%0d", waiting_cycle_count);
        $display("Selections=%0d", selection_count);

        $finish;
    end
endmodule
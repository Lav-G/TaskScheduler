`timescale 1ns/1ps

module fixed_priority_tb;

    reg [3:0] valid;
    reg [1:0] p0,p1,p2,p3;
    reg [1:0] id0,id1,id2,id3;
    wire [1:0] selected_task;
    wire selection_valid;

    fixed_priority_scheduler uut (
        .valid(valid),
        .task0_priority(p0), .task1_priority(p1),
        .task2_priority(p2), .task3_priority(p3),
        .task0_id(id0), .task1_id(id1),
        .task2_id(id2), .task3_id(id3),
        .selected_task(selected_task),
        .selection_valid(selection_valid)
    );

    initial begin
        id0=0; id1=1; id2=2; id3=3;

        p0=2; p1=1; p2=3; p3=2;
        valid=4'b1111;
        #10;
        $display("Fixed Priority selected = %0d", selected_task);

        p0=0; p1=3; p2=2; p3=1;
        valid=4'b1111;
        #10;
        $display("Fixed Priority selected = %0d", selected_task);

        valid=4'b0000;
        #10;
        $display("No valid tasks; selection_valid = %b", selection_valid);

        // Regression for the priority-3 bug (old design could never pick it)
        p0=2; p1=2; p2=3; p3=2;
        valid=4'b0100;
        #10;
        $display("Only priority-3 task valid, selected = %0d (expect 2), valid=%b", selected_task, selection_valid);

        $finish;
    end
endmodule
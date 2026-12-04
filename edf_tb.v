`timescale 1ns/1ps

module edf_tb;

    reg [3:0] valid;
    reg [7:0] d0,d1,d2,d3;
    reg [1:0] id0,id1,id2,id3;
    wire [1:0] selected_task;
    wire selection_valid;

    edf_scheduler uut (
        .valid(valid),
        .task0_deadline(d0), .task1_deadline(d1),
        .task2_deadline(d2), .task3_deadline(d3),
        .task0_id(id0), .task1_id(id1),
        .task2_id(id2), .task3_id(id3),
        .selected_task(selected_task),
        .selection_valid(selection_valid)
    );

    initial begin
        id0=0; id1=1; id2=2; id3=3;
        d0=30; d1=20; d2=40; d3=15;
        valid=4'b1111;

        #10;
        $display("EDF selected = %0d", selected_task);

        valid=4'b1011;
        #10;
        $display("EDF with slot 2 unavailable selected = %0d", selected_task);

        $finish;
    end
endmodule
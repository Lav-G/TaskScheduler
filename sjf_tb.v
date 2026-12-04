`timescale 1ns/1ps

module sjf_tb;

    reg [3:0] valid;

    reg [7:0] execution0;
    reg [7:0] execution1;
    reg [7:0] execution2;
    reg [7:0] execution3;

    reg [1:0] id0;
    reg [1:0] id1;
    reg [1:0] id2;
    reg [1:0] id3;

    wire [1:0] selected_task;
    wire selection_valid;

    sjf_scheduler uut (
        .valid(valid),
        .task0_execution(execution0),
        .task1_execution(execution1),
        .task2_execution(execution2),
        .task3_execution(execution3),
        .task0_id(id0),
        .task1_id(id1),
        .task2_id(id2),
        .task3_id(id3),
        .selected_task(selected_task),
        .selection_valid(selection_valid)
    );

    initial begin
        id0 = 2'd0;
        id1 = 2'd1;
        id2 = 2'd2;
        id3 = 2'd3;

        execution0 = 8'd5;
        execution1 = 8'd8;
        execution2 = 8'd4;
        execution3 = 8'd6;

        valid = 4'b1111;

        #10;
        $display("SJF Selected Task = %0d", selected_task);
        $display("Selection Valid = %b", selection_valid);

        valid = 4'b1011;
        #10;
        $display("After removing T2: SJF Selected Task = %0d", selected_task);

        valid = 4'b1010;
        #10;
        $display("After removing T0: SJF Selected Task = %0d", selected_task);

        $finish;
    end
endmodule
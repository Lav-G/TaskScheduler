`timescale 1ns/1ps

module task_queue_tb;

    reg clk, reset, task_valid;
    reg [1:0] task_id, task_priority;
    reg [7:0] task_arrival, task_deadline, task_execution;

    wire [1:0] task0_id, task0_priority;
    wire [7:0] task0_arrival, task0_deadline, task0_execution;
    wire [1:0] task1_id, task1_priority;
    wire [7:0] task1_arrival, task1_deadline, task1_execution;
    wire [1:0] task2_id, task2_priority;
    wire [7:0] task2_arrival, task2_deadline, task2_execution;
    wire [1:0] task3_id, task3_priority;
    wire [7:0] task3_arrival, task3_deadline, task3_execution;
    wire [3:0] valid;

    task_queue uut (
        .clk(clk), .reset(reset), .task_valid(task_valid),
        .task_id(task_id), .task_priority(task_priority),
        .task_arrival(task_arrival), .task_deadline(task_deadline),
        .task_execution(task_execution),
        .task0_id(task0_id), .task0_priority(task0_priority),
        .task0_arrival(task0_arrival), .task0_deadline(task0_deadline),
        .task0_execution(task0_execution),
        .task1_id(task1_id), .task1_priority(task1_priority),
        .task1_arrival(task1_arrival), .task1_deadline(task1_deadline),
        .task1_execution(task1_execution),
        .task2_id(task2_id), .task2_priority(task2_priority),
        .task2_arrival(task2_arrival), .task2_deadline(task2_deadline),
        .task2_execution(task2_execution),
        .task3_id(task3_id), .task3_priority(task3_priority),
        .task3_arrival(task3_arrival), .task3_deadline(task3_deadline),
        .task3_execution(task3_execution),
        .valid(valid)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0; reset = 1; task_valid = 0;
        task_id = 0; task_priority = 0; task_arrival = 0;
        task_deadline = 0; task_execution = 0;

        #10 reset = 0;
        task_valid = 1;

        task_id=0; task_priority=2; task_arrival=0;
        task_deadline=30; task_execution=5; #10;

        task_id=1; task_priority=1; task_arrival=0;
        task_deadline=20; task_execution=8; #10;

        task_id=2; task_priority=3; task_arrival=2;
        task_deadline=40; task_execution=4; #10;

        task_id=3; task_priority=2; task_arrival=3;
        task_deadline=15; task_execution=6; #10;

        task_valid = 0;
        #20;
        $finish;
    end
endmodule
module task_queue (
    input  wire clk,
    input  wire reset,
    input  wire task_valid,
    input  wire [1:0] task_id,
    input  wire [1:0] task_priority,
    input  wire [7:0] task_arrival,
    input  wire [7:0] task_deadline,
    input  wire [7:0] task_execution,

    output reg [1:0] task0_id,
    output reg [1:0] task0_priority,
    output reg [7:0] task0_arrival,
    output reg [7:0] task0_deadline,
    output reg [7:0] task0_execution,

    output reg [1:0] task1_id,
    output reg [1:0] task1_priority,
    output reg [7:0] task1_arrival,
    output reg [7:0] task1_deadline,
    output reg [7:0] task1_execution,

    output reg [1:0] task2_id,
    output reg [1:0] task2_priority,
    output reg [7:0] task2_arrival,
    output reg [7:0] task2_deadline,
    output reg [7:0] task2_execution,

    output reg [1:0] task3_id,
    output reg [1:0] task3_priority,
    output reg [7:0] task3_arrival,
    output reg [7:0] task3_deadline,
    output reg [7:0] task3_execution,

    output reg [3:0] valid
);

    reg [1:0] write_ptr;

    always @(posedge clk) begin
        if (reset) begin
            write_ptr <= 2'b00;
            valid <= 4'b0000;

            task0_id <= 0; task0_priority <= 0; task0_arrival <= 0;
            task0_deadline <= 0; task0_execution <= 0;

            task1_id <= 0; task1_priority <= 0; task1_arrival <= 0;
            task1_deadline <= 0; task1_execution <= 0;

            task2_id <= 0; task2_priority <= 0; task2_arrival <= 0;
            task2_deadline <= 0; task2_execution <= 0;

            task3_id <= 0; task3_priority <= 0; task3_arrival <= 0;
            task3_deadline <= 0; task3_execution <= 0;
        end
        else if (task_valid) begin
            case (write_ptr)
                2'd0: begin
                    task0_id <= task_id;
                    task0_priority <= task_priority;
                    task0_arrival <= task_arrival;
                    task0_deadline <= task_deadline;
                    task0_execution <= task_execution;
                    valid[0] <= 1'b1;
                end
                2'd1: begin
                    task1_id <= task_id;
                    task1_priority <= task_priority;
                    task1_arrival <= task_arrival;
                    task1_deadline <= task_deadline;
                    task1_execution <= task_execution;
                    valid[1] <= 1'b1;
                end
                2'd2: begin
                    task2_id <= task_id;
                    task2_priority <= task_priority;
                    task2_arrival <= task_arrival;
                    task2_deadline <= task_deadline;
                    task2_execution <= task_execution;
                    valid[2] <= 1'b1;
                end
                2'd3: begin
                    task3_id <= task_id;
                    task3_priority <= task_priority;
                    task3_arrival <= task_arrival;
                    task3_deadline <= task_deadline;
                    task3_execution <= task_execution;
                    valid[3] <= 1'b1;
                end
            endcase

            if (write_ptr != 2'd3)
                write_ptr <= write_ptr + 1'b1;
        end
    end
endmodule
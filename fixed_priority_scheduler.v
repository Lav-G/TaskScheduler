// fixed_priority_scheduler.v (bug fix)
// Old version initialised best_priority to 2'b11 and used '<', so a task with
// priority 3 could never be selected. 3-bit compare value fixes this.
module fixed_priority_scheduler (
    input  wire [3:0] valid,
    input  wire [1:0] task0_priority,
    input  wire [1:0] task1_priority,
    input  wire [1:0] task2_priority,
    input  wire [1:0] task3_priority,
    input  wire [1:0] task0_id,
    input  wire [1:0] task1_id,
    input  wire [1:0] task2_id,
    input  wire [1:0] task3_id,
    output reg [1:0] selected_task,
    output reg selection_valid
);
    reg [2:0] best_priority;

    always @(*) begin
        selected_task   = 2'b00;
        selection_valid = 1'b0;
        best_priority   = 3'b100;          // larger than any 2-bit priority

        if (valid[0] && ({1'b0,task0_priority} < best_priority)) begin
            best_priority = {1'b0,task0_priority};
            selected_task = task0_id; selection_valid = 1'b1;
        end
        if (valid[1] && ({1'b0,task1_priority} < best_priority)) begin
            best_priority = {1'b0,task1_priority};
            selected_task = task1_id; selection_valid = 1'b1;
        end
        if (valid[2] && ({1'b0,task2_priority} < best_priority)) begin
            best_priority = {1'b0,task2_priority};
            selected_task = task2_id; selection_valid = 1'b1;
        end
        if (valid[3] && ({1'b0,task3_priority} < best_priority)) begin
            best_priority = {1'b0,task3_priority};
            selected_task = task3_id; selection_valid = 1'b1;
        end
    end
endmodule

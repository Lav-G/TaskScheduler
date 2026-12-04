// performance_monitor.v  (updated)
// task_waiting is now a 3-bit count: number of ready tasks waiting this cycle
// (so waiting_cycle_count = sum of waiting cycles over all tasks).
module performance_monitor (
    input wire clk,
    input wire reset,
    input wire task_completed,
    input wire deadline_missed,
    input wire [2:0] task_waiting,
    input wire scheduler_selected,

    output reg [15:0] completed_count,
    output reg [15:0] deadline_miss_count,
    output reg [31:0] waiting_cycle_count,
    output reg [15:0] selection_count
);
    always @(posedge clk) begin
        if (reset) begin
            completed_count     <= 0;
            deadline_miss_count <= 0;
            waiting_cycle_count <= 0;
            selection_count     <= 0;
        end else begin
            if (task_completed)     completed_count     <= completed_count + 1'b1;
            if (deadline_missed)    deadline_miss_count <= deadline_miss_count + 1'b1;
            if (scheduler_selected) selection_count     <= selection_count + 1'b1;
            waiting_cycle_count <= waiting_cycle_count + task_waiting;
        end
    end
endmodule

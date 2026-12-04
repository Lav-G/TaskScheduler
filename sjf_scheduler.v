module sjf_scheduler (
    input wire [3:0] valid,

    input wire [7:0] task0_execution,
    input wire [7:0] task1_execution,
    input wire [7:0] task2_execution,
    input wire [7:0] task3_execution,

    input wire [1:0] task0_id,
    input wire [1:0] task1_id,
    input wire [1:0] task2_id,
    input wire [1:0] task3_id,

    output reg [1:0] selected_task,
    output reg selection_valid
);

    reg [7:0] shortest_execution;

    always @(*) begin
        selected_task = 2'b00;
        selection_valid = 1'b0;
        shortest_execution = 8'hFF;

        if (valid[0] && (task0_execution < shortest_execution)) begin
            shortest_execution = task0_execution;
            selected_task = task0_id;
            selection_valid = 1'b1;
        end

        if (valid[1] && (task1_execution < shortest_execution)) begin
            shortest_execution = task1_execution;
            selected_task = task1_id;
            selection_valid = 1'b1;
        end

        if (valid[2] && (task2_execution < shortest_execution)) begin
            shortest_execution = task2_execution;
            selected_task = task2_id;
            selection_valid = 1'b1;
        end

        if (valid[3] && (task3_execution < shortest_execution)) begin
            shortest_execution = task3_execution;
            selected_task = task3_id;
            selection_valid = 1'b1;
        end
    end
endmodule
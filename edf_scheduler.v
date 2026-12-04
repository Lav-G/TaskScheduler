module edf_scheduler (
    input wire [3:0] valid,

    input wire [7:0] task0_deadline,
    input wire [7:0] task1_deadline,
    input wire [7:0] task2_deadline,
    input wire [7:0] task3_deadline,

    input wire [1:0] task0_id,
    input wire [1:0] task1_id,
    input wire [1:0] task2_id,
    input wire [1:0] task3_id,

    output reg [1:0] selected_task,
    output reg selection_valid
);

    reg [7:0] best_deadline;

    always @(*) begin
        selected_task = 2'b00;
        selection_valid = 1'b0;
        best_deadline = 8'hFF;

        if (valid[0] && (task0_deadline < best_deadline)) begin
            best_deadline = task0_deadline;
            selected_task = task0_id;
            selection_valid = 1'b1;
        end

        if (valid[1] && (task1_deadline < best_deadline)) begin
            best_deadline = task1_deadline;
            selected_task = task1_id;
            selection_valid = 1'b1;
        end

        if (valid[2] && (task2_deadline < best_deadline)) begin
            best_deadline = task2_deadline;
            selected_task = task2_id;
            selection_valid = 1'b1;
        end

        if (valid[3] && (task3_deadline < best_deadline)) begin
            best_deadline = task3_deadline;
            selected_task = task3_id;
            selection_valid = 1'b1;
        end
    end
endmodule
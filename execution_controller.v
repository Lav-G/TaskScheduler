module execution_controller (
    input wire clk,
    input wire reset,
    input wire start,
    input wire [7:0] execution_time,

    output reg busy,
    output reg task_done,
    output reg [7:0] remaining_cycles
);

    always @(posedge clk) begin
        if (reset) begin
            busy <= 1'b0;
            task_done <= 1'b0;
            remaining_cycles <= 0;
        end
        else begin
            task_done <= 1'b0;

            if (start && !busy) begin
                busy <= 1'b1;
                remaining_cycles <= execution_time;
            end
            else if (busy) begin
                if (remaining_cycles <= 8'd1) begin
                    remaining_cycles <= 0;
                    busy <= 1'b0;
                    task_done <= 1'b1;
                end
                else begin
                    remaining_cycles <= remaining_cycles - 1'b1;
                end
            end
        end
    end
endmodule
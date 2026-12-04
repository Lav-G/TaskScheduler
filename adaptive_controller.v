module adaptive_controller (
    input wire deadline_pressure,
    input wire starvation_flag,
    input wire short_job_pressure,
    input wire priority_pressure,

    output reg [2:0] selected_mode
);

    always @(*) begin
        if (deadline_pressure)
            selected_mode = 3'b010;       // EDF
        else if (starvation_flag)
            selected_mode = 3'b001;       // Round Robin
        else if (short_job_pressure)
            selected_mode = 3'b011;       // SJF
        else
            selected_mode = 3'b000;       // Fixed Priority
    end
endmodule
module round_robin_scheduler #(
    parameter QUANTUM = 4
)(
    input wire clk,
    input wire reset,
    input wire enable,
    input wire [3:0] valid,

    output reg [1:0] selected_slot,
    output reg selection_valid,
    output reg quantum_expired
);

    reg [1:0] pointer;
    reg [3:0] quantum_count;
    reg [1:0] chosen;
    integer offset;
    integer idx;
    reg found;

    always @(*) begin
        chosen = pointer;
        found = 1'b0;

        for (offset = 0; offset < 4; offset = offset + 1) begin
            idx = pointer + offset;
            if (idx >= 4)
                idx = idx - 4;

            if (!found && valid[idx]) begin
                chosen = idx[1:0];
                found = 1'b1;
            end
        end
    end

    always @(posedge clk) begin
        if (reset) begin
            pointer <= 2'b00;
            quantum_count <= 0;
            selected_slot <= 2'b00;
            selection_valid <= 1'b0;
            quantum_expired <= 1'b0;
        end
        else if (enable) begin
            selection_valid <= found;
            selected_slot <= chosen;
            quantum_expired <= 1'b0;

            if (found) begin
                if (quantum_count == QUANTUM-1) begin
                    quantum_count <= 0;
                    quantum_expired <= 1'b1;

                    if (chosen == 2'd3)
                        pointer <= 2'd0;
                    else
                        pointer <= chosen + 1'b1;
                end
                else begin
                    quantum_count <= quantum_count + 1'b1;
                end
            end
        end
        else begin
            selection_valid <= 1'b0;
            quantum_expired <= 1'b0;
        end
    end
endmodule
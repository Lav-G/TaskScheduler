// Configurable hardware task scheduler with automatic adaptive policy selection.
// Task IDs are loaded into matching queue slots (T0..T3). Execution is non-preemptive.
module scheduler_top #(
    parameter DL_TH = 6,
    parameter STARVE_TH = 12,
    parameter SJ_TH = 4
)(
    input wire clk, reset,
    input wire task_valid,
    input wire [1:0] task_id, task_priority,
    input wire [7:0] task_arrival, task_deadline, task_execution,
    input wire [2:0] schedule_mode,
    input wire run,
    input wire auto_adapt,
    input wire deadline_pressure, starvation_flag, short_job_pressure, priority_pressure,
    output reg [1:0] selected_task,
    output reg selection_valid,
    output wire [15:0] completed_count,
    output wire [15:0] deadline_miss_count,
    output wire [31:0] waiting_cycle_count,
    output wire [15:0] selection_count,
    output wire busy, task_done,
    output wire [7:0] remaining_cycles,
    output wire [1:0] current_task,
    output wire all_done,
    output reg [7:0] cycle_count,
    output reg [15:0] turnaround_sum,
    output wire [2:0] active_mode
);
    wire [1:0] t0_id,t1_id,t2_id,t3_id;
    wire [1:0] t0_p,t1_p,t2_p,t3_p;
    wire [7:0] t0_a,t1_a,t2_a,t3_a;
    wire [7:0] t0_d,t1_d,t2_d,t3_d;
    wire [7:0] t0_e,t1_e,t2_e,t3_e;
    wire [3:0] valid;
    wire [1:0] fp_task, edf_task, sjf_task;
    wire fp_valid, edf_valid, sjf_valid;
    wire [1:0] rr_slot;
    wire rr_valid, rr_expired;
    wire [2:0] adaptive_mode;

    reg [3:0] done_mask;
    wire [3:0] arrived = {(cycle_count >= t3_a),(cycle_count >= t2_a),
                          (cycle_count >= t1_a),(cycle_count >= t0_a)};
    wire [3:0] ready = valid & ~done_mask & arrived;
    assign all_done = (valid != 4'b0000) && ((valid & ~done_mask) == 4'b0000);

    // Derive adaptive workload flags from READY tasks. External flags remain
    // available when auto_adapt=0 for controlled tests and manual operation.
    wire [31:0] all_dl = {t3_d,t2_d,t1_d,t0_d};
    wire [31:0] all_ex = {t3_e,t2_e,t1_e,t0_e};
    wire [31:0] all_ar = {t3_a,t2_a,t1_a,t0_a};
    wire [7:0] all_pr = {t3_p,t2_p,t1_p,t0_p};
    wire [3:0] dl_p, st_p, sj_p, pr_p;
    genvar gi;
    generate
        for (gi=0; gi<4; gi=gi+1) begin : flags
            wire signed [10:0] slack = $signed({3'b000,all_dl[gi*8 +: 8]})
                                     - $signed({3'b000,cycle_count})
                                     - $signed({3'b000,all_ex[gi*8 +: 8]});
            assign dl_p[gi] = ready[gi] && (slack <= DL_TH);
            assign st_p[gi] = ready[gi] && ((cycle_count-all_ar[gi*8 +: 8]) > STARVE_TH);
            assign sj_p[gi] = ready[gi] && (all_ex[gi*8 +: 8] <= SJ_TH);
            assign pr_p[gi] = ready[gi] && (all_pr[gi*2 +: 2] == 2'd0);
        end
    endgenerate
    wire f_deadline = auto_adapt ? (|dl_p) : deadline_pressure;
    wire f_starve   = auto_adapt ? (|st_p) : starvation_flag;
    wire f_short    = auto_adapt ? (|sj_p) : short_job_pressure;
    wire f_prio     = auto_adapt ? (|pr_p) : priority_pressure;

    task_queue queue_inst (
        .clk(clk),.reset(reset),.task_valid(task_valid),.task_id(task_id),
        .task_priority(task_priority),.task_arrival(task_arrival),
        .task_deadline(task_deadline),.task_execution(task_execution),
        .task0_id(t0_id),.task0_priority(t0_p),.task0_arrival(t0_a),.task0_deadline(t0_d),.task0_execution(t0_e),
        .task1_id(t1_id),.task1_priority(t1_p),.task1_arrival(t1_a),.task1_deadline(t1_d),.task1_execution(t1_e),
        .task2_id(t2_id),.task2_priority(t2_p),.task2_arrival(t2_a),.task2_deadline(t2_d),.task2_execution(t2_e),
        .task3_id(t3_id),.task3_priority(t3_p),.task3_arrival(t3_a),.task3_deadline(t3_d),.task3_execution(t3_e),
        .valid(valid)
    );
    fixed_priority_scheduler fp_inst(.valid(ready),.task0_priority(t0_p),.task1_priority(t1_p),
        .task2_priority(t2_p),.task3_priority(t3_p),.task0_id(t0_id),.task1_id(t1_id),
        .task2_id(t2_id),.task3_id(t3_id),.selected_task(fp_task),.selection_valid(fp_valid));
    round_robin_scheduler rr_inst(.clk(clk),.reset(reset),.enable(1'b1),.valid(ready),
        .selected_slot(rr_slot),.selection_valid(rr_valid),.quantum_expired(rr_expired));
    edf_scheduler edf_inst(.valid(ready),.task0_deadline(t0_d),.task1_deadline(t1_d),
        .task2_deadline(t2_d),.task3_deadline(t3_d),.task0_id(t0_id),.task1_id(t1_id),
        .task2_id(t2_id),.task3_id(t3_id),.selected_task(edf_task),.selection_valid(edf_valid));
    sjf_scheduler sjf_inst(.valid(ready),.task0_execution(t0_e),.task1_execution(t1_e),
        .task2_execution(t2_e),.task3_execution(t3_e),.task0_id(t0_id),.task1_id(t1_id),
        .task2_id(t2_id),.task3_id(t3_id),.selected_task(sjf_task),.selection_valid(sjf_valid));
    adaptive_controller adaptive_inst(.deadline_pressure(f_deadline),.starvation_flag(f_starve),
        .short_job_pressure(f_short),.priority_pressure(f_prio),.selected_mode(adaptive_mode));

    reg [2:0] eff_mode;
    always @(*) begin
        eff_mode = (schedule_mode == 3'b100) ? adaptive_mode : schedule_mode;
        case (eff_mode)
            3'b000: begin selected_task=fp_task; selection_valid=fp_valid; end
            3'b001: begin selected_task=rr_slot; selection_valid=rr_valid; end
            3'b010: begin selected_task=edf_task; selection_valid=edf_valid; end
            3'b011: begin selected_task=sjf_task; selection_valid=sjf_valid; end
            default: begin selected_task=fp_task; selection_valid=fp_valid; end
        endcase
        if (schedule_mode > 3'b100) begin selected_task=2'b00; selection_valid=1'b0; end
    end
    assign active_mode = eff_mode;

    reg [7:0] sel_exec, cur_dl, cur_arr;
    reg [1:0] cur_task;
    always @(*) begin
        case (selected_task)
            2'd0: sel_exec=t0_e; 2'd1: sel_exec=t1_e;
            2'd2: sel_exec=t2_e; default: sel_exec=t3_e;
        endcase
        case (cur_task)
            2'd0: begin cur_dl=t0_d; cur_arr=t0_a; end
            2'd1: begin cur_dl=t1_d; cur_arr=t1_a; end
            2'd2: begin cur_dl=t2_d; cur_arr=t2_a; end
            default: begin cur_dl=t3_d; cur_arr=t3_a; end
        endcase
    end
    assign current_task=cur_task;

    localparam IDLE=1'b0, RUN=1'b1;
    reg state;
    wire dispatch=(state==IDLE) && run && !all_done && selection_valid && ready[selected_task];
    execution_controller exec_inst(.clk(clk),.reset(reset),.start(dispatch),.execution_time(sel_exec),
        .busy(busy),.task_done(task_done),.remaining_cycles(remaining_cycles));
    wire task_completed=(state==RUN) && task_done;
    wire deadline_missed=task_completed && (cycle_count > cur_dl);
    always @(posedge clk) begin
        if (reset) begin
            state<=IDLE; done_mask<=4'b0000; cur_task<=2'd0;
            cycle_count<=8'd0; turnaround_sum<=16'd0;
        end else begin
            if (run && !all_done) cycle_count<=cycle_count+1'b1;
            case (state)
                IDLE: if (dispatch) begin cur_task<=selected_task; state<=RUN; end
                RUN: if (task_done) begin
                    done_mask[cur_task]<=1'b1;
                    turnaround_sum<=turnaround_sum+(cycle_count-cur_arr);
                    state<=IDLE;
                end
            endcase
        end
    end
    wire [2:0] n_ready=ready[0]+ready[1]+ready[2]+ready[3];
    wire [2:0] waiting_now=(run && !all_done) ? ((state==RUN) ? n_ready-1'b1 : n_ready) : 3'd0;
    performance_monitor perf_inst(.clk(clk),.reset(reset),.task_completed(task_completed),
        .deadline_missed(deadline_missed),.task_waiting(waiting_now),.scheduler_selected(dispatch),
        .completed_count(completed_count),.deadline_miss_count(deadline_miss_count),
        .waiting_cycle_count(waiting_cycle_count),.selection_count(selection_count));
endmodule

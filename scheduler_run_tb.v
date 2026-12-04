`timescale 1ns/1ps
// Runs the SAME 4-task workload through every mode and prints the metrics.
module scheduler_run_tb;
    reg clk=0, reset=1, task_valid=0, run=0;
    reg [1:0] task_id=0, task_priority=0;
    reg [7:0] task_arrival=0, task_deadline=0, task_execution=0;
    reg [2:0] schedule_mode=0;
    reg deadline_pressure=0, starvation_flag=0, short_job_pressure=0, priority_pressure=0;

    wire [1:0] selected_task, current_task;
    wire selection_valid, busy, task_done, all_done;
    wire [15:0] completed_count, deadline_miss_count, selection_count, turnaround_sum;
    wire [31:0] waiting_cycle_count;
    wire [7:0] remaining_cycles, cycle_count;

    scheduler_top uut (.clk(clk),.reset(reset),.task_valid(task_valid),.task_id(task_id),
        .task_priority(task_priority),.task_arrival(task_arrival),.task_deadline(task_deadline),
        .task_execution(task_execution),.schedule_mode(schedule_mode),.run(run),.auto_adapt(1'b0),
        .deadline_pressure(deadline_pressure),.starvation_flag(starvation_flag),
        .short_job_pressure(short_job_pressure),.priority_pressure(priority_pressure),
        .selected_task(selected_task),.selection_valid(selection_valid),
        .completed_count(completed_count),.deadline_miss_count(deadline_miss_count),
        .waiting_cycle_count(waiting_cycle_count),.selection_count(selection_count),
        .busy(busy),.task_done(task_done),.remaining_cycles(remaining_cycles),
        .current_task(current_task),.all_done(all_done),.cycle_count(cycle_count),
        .turnaround_sum(turnaround_sum),.active_mode());

    always #5 clk = ~clk;

    // print dispatch order
    always @(posedge clk) if (uut.dispatch) $write(" T%0d", selected_task);

    task load(input [1:0] id, input [1:0] p, input [7:0] a, d, e);
    begin
        @(negedge clk);
        task_valid=1; task_id=id; task_priority=p; task_arrival=a; task_deadline=d; task_execution=e;
    end
    endtask

    task run_mode(input [2:0] mode, input dp, input sf, input sj, input [8*20-1:0] name);
    begin
        schedule_mode=mode; deadline_pressure=dp; starvation_flag=sf; short_job_pressure=sj;
        run=0; reset=1; task_valid=0;
        repeat (2) @(negedge clk);
        reset=0;
        load(0,2,0,30,5); load(1,1,0,20,8); load(2,3,2,40,4); load(3,2,3,15,6);
        @(negedge clk); task_valid=0;
        @(negedge clk); run=1;
        $write("%0s order:", name);
        wait (all_done);
        @(negedge clk);
        $display("\n   done=%0d  misses=%0d  total_wait=%0d  turnaround_sum=%0d  cycles=%0d",
                 completed_count, deadline_miss_count, waiting_cycle_count, turnaround_sum, cycle_count);
    end
    endtask

    initial begin
        run_mode(3'b000,0,0,0,"FixedPriority ");
        run_mode(3'b001,0,0,0,"RoundRobin    ");
        run_mode(3'b010,0,0,0,"EDF           ");
        run_mode(3'b011,0,0,0,"SJF           ");
        run_mode(3'b100,1,0,0,"Adaptive(DL)  ");
        run_mode(3'b100,0,1,0,"Adaptive(STRV)");
        run_mode(3'b100,0,0,1,"Adaptive(SHORT)");
        $finish;
    end
    initial begin #20000 $display("TIMEOUT"); $finish; end
endmodule

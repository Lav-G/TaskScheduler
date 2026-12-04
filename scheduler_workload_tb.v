`timescale 1ns/1ps
// Four-workload comparison used by the final report. Adaptive mode is automatic.
// Thresholds: DL_TH=6, STARVE_TH=12, SJ_TH=4; fixed before evaluation.
module scheduler_workload_tb;
    reg clk=0, reset=1, task_valid=0, run=0, auto_adapt=0;
    reg [1:0] task_id=0, task_priority=0;
    reg [7:0] task_arrival=0, task_deadline=0, task_execution=0;
    reg [2:0] schedule_mode=0;
    wire [1:0] selected_task, current_task;
    wire selection_valid, busy, task_done, all_done;
    wire [15:0] completed_count, deadline_miss_count, selection_count, turnaround_sum;
    wire [31:0] waiting_cycle_count;
    wire [7:0] remaining_cycles, cycle_count;
    wire [2:0] active_mode;

    scheduler_top uut(
        .clk(clk),.reset(reset),.task_valid(task_valid),.task_id(task_id),
        .task_priority(task_priority),.task_arrival(task_arrival),.task_deadline(task_deadline),
        .task_execution(task_execution),.schedule_mode(schedule_mode),.run(run),.auto_adapt(auto_adapt),
        .deadline_pressure(1'b0),.starvation_flag(1'b0),.short_job_pressure(1'b0),.priority_pressure(1'b0),
        .selected_task(selected_task),.selection_valid(selection_valid),
        .completed_count(completed_count),.deadline_miss_count(deadline_miss_count),
        .waiting_cycle_count(waiting_cycle_count),.selection_count(selection_count),
        .busy(busy),.task_done(task_done),.remaining_cycles(remaining_cycles),
        .current_task(current_task),.all_done(all_done),.cycle_count(cycle_count),
        .turnaround_sum(turnaround_sum),.active_mode(active_mode)
    );
    always #5 clk=~clk;

    reg [7:0] w_pri[0:15], w_arr[0:15], w_dl[0:15], w_ex[0:15];
    initial begin
        // A: normal mix
        w_pri[0]=2; w_arr[0]=0; w_dl[0]=30; w_ex[0]=5;
        w_pri[1]=1; w_arr[1]=0; w_dl[1]=20; w_ex[1]=8;
        w_pri[2]=3; w_arr[2]=2; w_dl[2]=40; w_ex[2]=4;
        w_pri[3]=2; w_arr[3]=3; w_dl[3]=15; w_ex[3]=6;
        // B: tight deadlines
        w_pri[4]=2; w_arr[4]=0; w_dl[4]=12; w_ex[4]=5;
        w_pri[5]=1; w_arr[5]=0; w_dl[5]=20; w_ex[5]=8;
        w_pri[6]=3; w_arr[6]=1; w_dl[6]=9;  w_ex[6]=4;
        w_pri[7]=2; w_arr[7]=1; w_dl[7]=14; w_ex[7]=3;
        // C: one long high-priority job plus short jobs
        w_pri[8]=1;  w_arr[8]=0; w_dl[8]=60; w_ex[8]=20;
        w_pri[9]=2;  w_arr[9]=0; w_dl[9]=40; w_ex[9]=3;
        w_pri[10]=2; w_arr[10]=0; w_dl[10]=40; w_ex[10]=2;
        w_pri[11]=3; w_arr[11]=0; w_dl[11]=50; w_ex[11]=4;
        // D: high-priority tasks dominate; short low-priority jobs risk starvation
        w_pri[12]=0; w_arr[12]=0; w_dl[12]=50; w_ex[12]=10;
        w_pri[13]=0; w_arr[13]=2; w_dl[13]=50; w_ex[13]=10;
        w_pri[14]=3; w_arr[14]=0; w_dl[14]=50; w_ex[14]=3;
        w_pri[15]=3; w_arr[15]=0; w_dl[15]=50; w_ex[15]=3;
    end

    always @(posedge clk) if (uut.dispatch) begin
        if (schedule_mode==3'b100) $write(" T%0d[m%0d]",selected_task,active_mode);
        else $write(" T%0d",selected_task);
    end

    task load(input integer k, input integer wl);
    begin
        @(negedge clk);
        task_valid=1; task_id=k; task_priority=w_pri[wl*4+k];
        task_arrival=w_arr[wl*4+k]; task_deadline=w_dl[wl*4+k]; task_execution=w_ex[wl*4+k];
    end
    endtask

    task run_case(input integer wl, input [2:0] mode, input [8*12-1:0] name);
    begin
        schedule_mode=mode; auto_adapt=(mode==3'b100);
        run=0; reset=1; task_valid=0;
        repeat(2) @(negedge clk);
        reset=0;
        load(0,wl); load(1,wl); load(2,wl); load(3,wl);
        @(negedge clk); task_valid=0;
        @(negedge clk); run=1;
        $write(" %0s order:",name);
        wait(all_done);
        @(negedge clk);
        $display("\n     misses=%0d total_wait=%0d turnaround_sum=%0d cycles=%0d",
                 deadline_miss_count,waiting_cycle_count,turnaround_sum,cycle_count);
    end
    endtask

    integer wl;
    initial begin
        for(wl=0; wl<4; wl=wl+1) begin
            $display("==== Workload %0s ====",(wl==0)?"A (normal)":(wl==1)?"B (tight deadlines)":(wl==2)?"C (short jobs)":"D (priority dominance)");
            run_case(wl,3'b000,"FixedPrio");
            run_case(wl,3'b001,"RoundRobin");
            run_case(wl,3'b010,"EDF");
            run_case(wl,3'b011,"SJF");
            run_case(wl,3'b100,"Adaptive");
        end
        $finish;
    end
    initial begin #400000; $display("TIMEOUT"); $finish; end
endmodule

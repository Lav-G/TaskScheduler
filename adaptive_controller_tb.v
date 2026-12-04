`timescale 1ns/1ps

module adaptive_controller_tb;

    reg deadline_pressure;
    reg starvation_flag;
    reg short_job_pressure;
    reg priority_pressure;

    wire [2:0] selected_mode;

    adaptive_controller uut (
        .deadline_pressure(deadline_pressure),
        .starvation_flag(starvation_flag),
        .short_job_pressure(short_job_pressure),
        .priority_pressure(priority_pressure),
        .selected_mode(selected_mode)
    );

    initial begin
        deadline_pressure=0;
        starvation_flag=0;
        short_job_pressure=0;
        priority_pressure=0;

        #10 $display("Normal workload -> mode %b", selected_mode);

        deadline_pressure=1;
        starvation_flag=0;
        short_job_pressure=1;
        #10 $display("Deadline pressure -> mode %b", selected_mode);

        deadline_pressure=0;
        starvation_flag=1;
        short_job_pressure=0;
        #10 $display("Starvation -> mode %b", selected_mode);

        deadline_pressure=0;
        starvation_flag=0;
        short_job_pressure=1;
        #10 $display("Short-job pressure -> mode %b", selected_mode);

        $finish;
    end
endmodule
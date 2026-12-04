# Configurable Hardware Task Scheduler with Adaptive Arbitration

Verilog RTL mini-project for a four-task, non-preemptive hardware scheduler.
The project supports Fixed Priority, Round Robin, Earliest Deadline First (EDF),
Shortest Job First (SJF), and an adaptive mode that chooses among those policies.

## Final implementation

- `scheduler_top.v` is the top module and integrates queueing, policy selection,
  arrival-time eligibility, execution, completion tracking, and performance counters.
- Adaptive mode (`schedule_mode = 3'b100`) supports two flag sources:
  - `auto_adapt = 1`: derive workload flags from READY tasks using `DL_TH=6`,
    `STARVE_TH=12`, and `SJ_TH=4`.
  - `auto_adapt = 0`: use the external pressure/flag inputs for controlled tests.
- `active_mode` reports the policy selected for the current dispatch decision:
  `000` Fixed Priority, `001` Round Robin, `010` EDF, `011` SJF.
- Task IDs are expected to be loaded into matching queue slots (T0 in slot 0, etc.).
- Execution is non-preemptive: one task runs to completion before another is dispatched.

## Design sources

Add these files as Vivado Design Sources and set `scheduler_top` as the top:

`task_queue.v`, `fixed_priority_scheduler.v`, `round_robin_scheduler.v`,
`edf_scheduler.v`, `sjf_scheduler.v`, `adaptive_controller.v`,
`execution_controller.v`, `performance_monitor.v`, `scheduler_top.v`.

## Timing constraint

Add `timing.xdc`. The final report uses a 20 ns clock period (50 MHz):

`create_clock -period 20.000 -name clk [get_ports clk]`

The report's synthesis/implementation figures are Vivado tool results for the
Artix-7 xc7a100tcsg324-1 target. The design was not programmed onto a physical FPGA.

## Testbenches

Add the following as Simulation Sources. Select one testbench as simulation top
at a time:

- Unit tests: `task_queue_tb`, `fixed_priority_tb`, `round_robin_tb`, `edf_tb`,
  `sjf_tb`, `adaptive_controller_tb`, `execution_controller_tb`,
  `performance_monitor_tb`.
- Integrated single-workload comparison: `scheduler_run_tb` (uses external adaptive flags).
- Final four-workload comparison: `scheduler_workload_tb` (uses automatic adaptive
  analysis and compares all five modes across workloads A–D).

For the four-workload experiment, use `scheduler_workload_tb` as the simulation
top and run long enough for all 20 policy/workload runs to complete.

## Scheduling and adaptive decision order

Adaptive selection checks deadline pressure first (EDF), then starvation
(Round Robin), then short-job pressure (SJF); otherwise it selects Fixed Priority.
The priority-pressure flag is derived and passed to the adaptive controller, but
is not a separate selection branch in the controller, matching the report's logic.

## Limitations

Four task slots; non-preemptive execution; fixed adaptive thresholds; no fairness
metric; no UART/display interface; no physical FPGA board demonstration. These
are documented limitations and possible future extensions in the report.

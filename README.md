# Adaptive Task Scheduling System Using Verilog HDL

## Project Overview

The **Adaptive Task Scheduling System** is a Verilog HDL-based project designed to manage and schedule multiple tasks using different scheduling algorithms.

The system supports five scheduling modes: Fixed Priority Scheduling, Round Robin (RR), Earliest Deadline First (EDF), Shortest Job First (SJF), and Adaptive Scheduling.

The main objective is to implement and compare different task scheduling techniques in hardware while introducing an adaptive controller that automatically selects an appropriate scheduling policy based on the workload characteristics.

## Objectives

- Design a hardware-based task scheduling system using Verilog HDL.
- Implement multiple scheduling algorithms within a single architecture.
- Develop an adaptive scheduling controller that analyses task parameters.
- Compare scheduling behaviour under different workload conditions.
- Simulate and evaluate the scheduling system using testbenches.
- Understand the application of scheduling algorithms in embedded and real-time systems.

## Scheduling Algorithms

The project implements the following scheduling policies:

| Mode | Scheduling Algorithm | Description |
|---|---|---|
| 000 | Fixed Priority | Selects tasks according to their assigned priority. |
| 001 | Round Robin | Distributes CPU time among ready tasks in a rotating order. |
| 010 | Earliest Deadline First | Selects the task with the earliest deadline. |
| 011 | Shortest Job First | Selects the task with the shortest execution time. |
| 100 | Adaptive Scheduling | Automatically selects a scheduling policy based on workload conditions. |

## Adaptive Scheduling Mechanism

The adaptive scheduling controller analyses the characteristics of ready tasks and determines which scheduling policy is most suitable.

The automatic workload analysis uses the following parameters:

- **Deadline Pressure:** Identifies tasks approaching their deadlines.
- **Starvation Pressure:** Identifies tasks that have been waiting for a long time.
- **Short Job Pressure:** Identifies workloads containing short execution-time tasks.
- **Priority Pressure:** Identifies high-priority tasks.

### Adaptive Thresholds

| Parameter | Threshold | Purpose |
|---|---:|---|
| DL_TH | 6 | Deadline pressure threshold |
| STARVE_TH | 12 | Starvation threshold |
| SJ_TH | 4 | Short-job execution threshold |

### Adaptive Selection Priority

The adaptive controller follows this decision order:

1. If deadline pressure is detected, select **Earliest Deadline First (EDF)**.
2. Otherwise, if starvation pressure is detected, select **Round Robin (RR)**.
3. Otherwise, if short-job pressure is detected, select **Shortest Job First (SJF)**.
4. If none of these conditions are detected, select **Fixed Priority Scheduling**.

The `auto_adapt` input controls the adaptive mechanism:

- `auto_adapt = 1`: Workload conditions and scheduling flags are generated automatically.
- `auto_adapt = 0`: Scheduling flags are supplied externally.

The `active_mode` output indicates the scheduling policy selected by the system.

## System Architecture

The design consists of the following major components:

1. **Task Input:** Provides task information such as task ID, priority, execution time, deadline and waiting age.
2. **Task Queue:** Stores and manages ready tasks.
3. **Scheduling Modules:** Implement the individual scheduling algorithms.
4. **Adaptive Controller:** Analyses workload conditions and selects the scheduling policy.
5. **Mode Selection Logic:** Selects the output of the appropriate scheduling algorithm.
6. **Execution Controller:** Manages task execution and completion.
7. **Dispatch FSM:** Controls the dispatch process.
8. **Performance Metrics:** Tracks relevant scheduling information.

## Project File Structure

```text
TaskScheduler_Final/
│
├── scheduler_top.v
├── task_queue.v
├── fixed_priority.v
├── round_robin.v
├── edf_scheduler.v
├── sjf_scheduler.v
├── adaptive_controller.v
├── mode_mux.v
├── execution_controller.v
├── dispatch_fsm.v
├── scheduler_run_tb.v
├── scheduler_workload_tb.v
├── timing.xdc
├── README.md
├── PROJECT_VERSION.txt
└── .gitignore
```

### Important Files

| File | Description |
|---|---|
| `scheduler_top.v` | Top-level module integrating the complete scheduling system. |
| `task_queue.v` | Manages the task queue. |
| `fixed_priority.v` | Implements fixed priority scheduling. |
| `round_robin.v` | Implements round robin scheduling. |
| `edf_scheduler.v` | Implements earliest deadline first scheduling. |
| `sjf_scheduler.v` | Implements shortest job first scheduling. |
| `adaptive_controller.v` | Implements adaptive scheduling decisions. |
| `mode_mux.v` | Selects the scheduling algorithm output. |
| `execution_controller.v` | Controls task execution and completion. |
| `dispatch_fsm.v` | Manages task dispatch using a finite state machine. |
| `scheduler_run_tb.v` | Testbench for running the scheduling system. |
| `scheduler_workload_tb.v` | Compares scheduling modes across different workloads. |
| `timing.xdc` | Defines the clock timing constraint. |

## Simulation and Testing

The project includes two testbenches:

### 1. scheduler_run_tb.v

Used to test the scheduling system with externally supplied scheduling conditions.

### 2. scheduler_workload_tb.v

Used to compare the five scheduling modes across four different workload scenarios (A, B, C and D).

The workload testbench helps observe how different scheduling policies behave under varying task conditions and how the adaptive mode selects a scheduling policy.

## Tools and Technologies

- **Hardware Description Language:** Verilog HDL
- **Design and Simulation Environment:** Xilinx Vivado
- **Target FPGA:** Xilinx Artix-7
- **Target Device:** XC7A100TCSG324-1
- **Clock Constraint:** 20 ns (50 MHz)

## Design Specifications and Limitations

- Supports up to four tasks.
- Uses non-preemptive scheduling.
- Task IDs should correspond to their queue slots.
- Adaptive scheduling uses workload-based decision rules.
- The adaptive controller follows a fixed decision precedence.
- Priority pressure is derived and passed as a scheduling flag, but does not have a separate selection branch in the adaptive decision logic.

## Future Scope

The project can be extended through:

- Support for a larger number of tasks.
- Implementation of preemptive scheduling.
- Additional scheduling algorithms.
- More advanced adaptive decision-making techniques.
- Hardware implementation and testing on an FPGA development board.
- Further performance analysis under different workload conditions.

## Conclusion

The project demonstrates the implementation of multiple task scheduling algorithms using Verilog HDL. By integrating an adaptive scheduling controller, the system can analyse workload characteristics and select a suitable scheduling policy automatically.

The project provides a hardware-oriented approach to understanding task scheduling and its potential applications in embedded systems and real-time computing environments.

---

**Project:** Adaptive Task Scheduling System Using Verilog HDL  
**Domain:** Digital System Design / FPGA / Hardware Description Languages  
**Language:** Verilog HDL

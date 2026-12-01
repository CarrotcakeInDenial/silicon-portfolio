# Hammer Top-Down Hierarchical Flow

Undergraduate research, Berkeley Wireless Research Center (2023)  
Mentor: Harrison Liew  
Advisor: Prof. Borivoje Nikolić  
Report: [Hammer_Top_Down_Hierarchical_Flow.pdf](Hammer_Top_Down_Hierarchical_Flow.pdf)

[Hammer](https://github.com/ucb-bar/hammer) is BWRC's framework for building digital VLSI flows. It supported a bottom-up hierarchical flow. This project added a top-down flow, which partitions the design from the top level down to each partition.

- Built dependency graphs that define the execution order of partitioning steps generated from the chip hierarchy
- Mapped top-level and partition-level flow steps to Cadence Innovus Tcl commands
- Code: commit [e8471d91](https://github.com/ucb-bar/hammer/commit/e8471d91) on the `top_down_hier` branch (`hammer_build_systems.py`, `driver.py`, `cli_driver.py`, `mock_hier.yml`). Harrison Liew continued the Innovus implementation and tests on the same branch.

# Hammer: top-down hierarchical place-and-route flow

**Undergraduate research, Berkeley Wireless Research Center (BWRC), 2023.** Mentored by Harrison Liew, with Prof. Borivoje Nikolić.

[Hammer](https://github.com/ucb-bar/hammer) is BWRC's open-source framework for building digital VLSI flows from RTL. It already had a bottom-up hierarchical flow. My project added a **top-down** flow, where the chip is partitioned from the top level down to partition-level blocks.

## My contribution
- **Code:** commit [`e8471d91` "top down"](https://github.com/ucb-bar/hammer/commit/e8471d91) on branch `top_down_hier` (Sep 2023). It adds about 1.4K lines across `hammer/vlsi/hammer_build_systems.py`, `driver.py`, `cli_driver.py` and the `mock_hier` end-to-end test config.
- **Dependency graphs:** I built the dependency graphs that set the execution order for the partitioning steps generated from the chip hierarchy.
- **Innovus mapping:** I mapped the top-level and partition-level flow steps to Cadence Innovus Tcl commands, so the same physical design experiments could be repeated across configurations.
- **Handoff:** Harrison Liew continued from this commit (Makefile generation, partition constraints, the Innovus implementation and tests). See the `top_down_hier` branch history.

The write-up is in [Hammer_Top_Down_Hierarchical_Flow.pdf](Hammer_Top_Down_Hierarchical_Flow.pdf).

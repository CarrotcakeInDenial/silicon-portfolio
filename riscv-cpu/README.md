# 3-stage RISC-V CPU with a 4 KiB write-back cache

**EECS 151 ASIC project, UC Berkeley, Fall 2023.** Co-designed with **Vinay Agrawal**. Target technology: SkyWater 130 nm (sky130).

The full write-up is in [RISC-V_Processor_Design_Report.pdf](RISC-V_Processor_Design_Report.pdf).

## What we built
- **Pipeline:** a 3-stage RV32I CPU in Verilog. It handles data and control hazards with stall and forwarding logic (branch, ALU, store and CSR forwarding).
- **Datapath modules:** ALU and ALU decoder, immediate generator, branch comparator and branch logic, register file, and partial load/store units ([`src/`](src/)).
- **Caches:** a 4 KiB direct-mapped, **write-back** instruction cache and data cache ([`src/Cache.v`](src/Cache.v)). Each cache is an FSM (Idle, Cache, Read, Write) with 64 lines of 64 B, built from four data SRAMs and one metadata SRAM (valid, dirty and tag bits) from the sky130 SRAM library.
- **Verification:** unit testbenches and Python test-vector generators for the ALU, register file and partial load/store ([`tests/`](tests/)). We also ran RISC-V ISA assembly tests and C benchmarks at RTL and on the gate-level netlist.

## Implementation results (from the report)
| Metric | Value |
|---|---|
| Clock period / frequency | 45 ns / 22.2 MHz |
| Critical path, post-synthesis | 42.685 ns (slack 2.315 ns) |
| Critical path, post-place-and-route | 44.406 ns (slack 0.168 ns) |
| Floorplan area / density | about 1.09 mm² / 33.75% |
| Total power | about 6.0 mW |
| Cache benefit | about 2× fewer cycles on the course benchmarks (for example, CacheTest: 2.36M vs. 4.82M cycles) |

**Timing analysis.** After synthesis, the critical paths ran from the instruction cache through stage 2 (register file plus ALU, or register file plus partial store) into the stage-2/3 pipeline registers. After place-and-route, the critical path ran from the instruction cache to the data cache. The report proposes two fixes: splitting stage 2 into separate decode and execute stages (a 4-stage pipeline), and adding a branch predictor and set-associative caches.

## Repo layout
- `src/`: RTL and unit testbenches
- `tests/`: Python test-vector generators, assembly-test build files and C benchmarks
- `flow/`: Hammer configs for synthesis (Genus), place-and-route (Innovus) and simulation (VCS)

## Notes
- **Course-provided starter code:** the test harness (`riscv_test_harness.v`), memory and arbiter models (`Memory151.v`, `ExtMemModel.v`, `no_cache_mem.v`, `riscv_arbiter.v`, `riscv_top.v`), header files, testbench templates, benchmarks and flow templates were provided by the course staff.
- **Paths:** the flow files point to Berkeley instructional-server paths and EDA tools, so they won't run elsewhere without changes. They're included to show how the design was implemented.
- **Not included:** the upstream `riscv-tests` suite and build outputs.

# RISC-V CPU and Cache

EECS 151 ASIC Project, UC Berkeley (Fall 2023)  
Partner: Vinay Agrawal  
Report: [RISC-V_Processor_Design_Report.pdf](RISC-V_Processor_Design_Report.pdf)

## Design
- 3-stage RISC-V CPU in Verilog/SystemVerilog with stall and forwarding logic for data and control hazards
- 4 KiB direct-mapped, write-back cache designed as an FSM (Idle, Cache, Read, Write) using the SkyWater 130nm SRAM library
- Testbenches and Python test vector generators for the ALU, register file, partial load and partial store
- Synthesis and P&R with Cadence Genus and Innovus through Hammer

## Results
| | Value |
|---|---|
| Clock period | 45 ns (22.2 MHz) |
| Critical path (post-syn) | 42.685 ns, slack 2.315 ns |
| Critical path (post-PAR) | 44.406 ns, slack 0.168 ns |
| Floorplan area | 1,093,419 µm² (33.75% density) |
| Total power | 6.0 mW |
| CacheTest cycles | 4,817,122 with the direct-mapped cache (2.08x the ideal-memory baseline of 2,359,234) |

After P&R, the critical path ran from the ICache to the DCache through stage 2, which covers decode through execute. Splitting stage 2 into separate decode and execute stages would allow a shorter clock period.

## Files
- `src/`: RTL and testbenches
- `tests/`: test vector generators, assembly test setup and C benchmarks
- `flow/`: Hammer configs for synthesis, P&R and simulation

The test harness, memory models, arbiter, header files, testbench templates, benchmarks and flow templates were provided by the course. Flow files point to Berkeley instructional server paths.

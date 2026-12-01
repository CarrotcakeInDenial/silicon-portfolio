# Branch predictor design study

**CS 152 (Computer Architecture), UC Berkeley, Lab 3 open-ended portion.** Prof. Sophia Shao. Team: SooHyuk Cho, Brandon Tran and Daniel Chang.

We implemented and compared four branch predictors in a processor simulator: **tournament, gshare, gshare + bimodal hybrid, and perceptron**. We measured CPI and misprediction rate on benchmarks including dhrystone, median, multiply, qsort, spmv, towers and vvadd, and compared each design against a bimodal baseline. The best designs improved CPI on most benchmarks by about 20–50%. The misprediction rate went as low as about 2% on dhrystone.

The report, with tables and graphs, is in [Branch_Predictor_Study.pdf](Branch_Predictor_Study.pdf).

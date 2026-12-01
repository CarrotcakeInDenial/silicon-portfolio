# Branch predictor design study

**CS 152 (Computer Architecture), UC Berkeley, Lab 3 open-ended portion.** Prof. Sophia Shao. Team: SooHyuk Cho, Brandon Tran and Daniel Chang.

We implemented and compared four branch predictors in a processor simulator: **tournament, gshare, gshare + bimodal hybrid, and perceptron**. We measured CPI and misprediction rate on dhrystone, median, multiply, qsort, spmv, towers and vvadd, against a bimodal baseline.

- **Best gain:** the perceptron cut CPI on `median` from 2.336 to 1.805, about 23%. On `towers`, it went from 0.779 to 0.615, about 21%.
- **Tournament predictor:** misprediction rate was about 15% on average and about 2% on dhrystone, using about 29.7K bits of state.
- **Trade-offs:** no single predictor won on every benchmark. For example, every alternative was slower than bimodal on `qsort`. `median` was the hardest to predict because its branches depend on the input data.

The report, with tables and graphs, is in [Branch_Predictor_Study.pdf](Branch_Predictor_Study.pdf).

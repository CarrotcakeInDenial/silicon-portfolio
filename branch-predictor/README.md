# Branch Predictor Design

CS 152 Lab 3 open-ended portion, UC Berkeley (Prof. Sophia Shao)  
Team: SooHyuk Cho, Brandon Tran, Daniel Chang  
Report: [Branch_Predictor_Study.pdf](Branch_Predictor_Study.pdf)

- Implemented tournament, gshare, gshare + bimodal and perceptron branch predictors
- Compared CPI and misprediction rate against a bimodal baseline on dhrystone, median, multiply, qsort, spmv, towers and vvadd
- Perceptron reduced CPI on median from 2.336 to 1.805 and on towers from 0.779 to 0.615
- Tournament predictor averaged about 15% misprediction, down to 2% on dhrystone, with about 29.7K bits of state
- No predictor beat bimodal on every benchmark. Median was the hardest to predict since its branches depend on input data.

---
level: 1
layout: section
---

# Cross Validation

---
level: 3
hideInToc: true
---

# Cross Validation

- Big idea: What if, instead of holding out your dev set, you divide your train set into chunks, and use those chunks to make your modeling decisions?
- Usually a _better_ estimate than a single dev split, since every observation is used for both fitting and evaluation
  - The cost is fitting $k$ models instead of one
  - With lots of data, a single dev split is fine and cheaper
- Once you've made your modeling decision based upon the cross validated (CV) performance, you fit a final model using those parameters on your training set and then test
- If there are no modeling decisions, you can also use CV instead of a test set
  - Only provides an estimate of OOS performance
  - Might be your best bet in low data situations
  - But if you use the same CV scores to _choose_ a model and to _report_ its performance, the reported number is too optimistic. That's why a test set (or nested CV) is better

---
level: 2
---

# $k$-Fold Cross Validation in Practice

1. _Randomly_ assign the observations in your training set to $k$ roughly equal buckets, called _folds_ (5 or 10 are commonly used)
2. For each fold, $i \in \{1, \ldots, k\}$:
   - Fit the model to the data **not** in fold $i$
   - Use the model to predict outcomes for the data in fold $i$
3. Evaluate performance on these CV predictions
4. Fit a model to the entire training set
5. Test performance

<v-click>

When tuning, repeat steps 2 and 3 for each candidate setting (a value of $\lambda$, a choice of model, ...), pick the setting with the best CV performance, then fit it to the full training set and test

</v-click>

---
level: 2
---

# Selecting $k$ and Tradeoffs

- Higher values of $k$ put fewer observations into each test fold, and more observations into each model
- This requires fitting $k+1$ models, however! If model fitting is slow, you want to balance that in your selection of $k$
- There's also a statistical tradeoff:
  - Small $k$: each model is fit on less data than the final model, so CV error is _pessimistically biased_
  - Large $k$: less bias, but the $k$ fits are nearly identical, so the estimate has _higher variance_
  - This is why 5 or 10 is the usual default
- If you have $N$ observations, what happens if $k=N$?
  - This is called _Leave One Out Cross Validation (LOO-CV)_
  - Each model is fit on $N-1$ data points to predict an outcome for $1$ observation
  - Requires fitting $N+1$ models
- **In the final Problem Set, you'll implement parallelized LOO-CV!**

---
level: 2
---

# Leakage

- CV only estimates OOS performance if the held-out fold is _truly_ held out
- _Leakage_ is when information from the held-out data sneaks into fitting
- Any step that learns from the data has to happen _inside_ each fold, using only the training folds:
  - Selecting predictors (e.g., keeping the ones most correlated with $y$)
  - Scaling or centering variables
  - Imputing missing values
- Split by the structure of the data, not by row:
  - Clustered data (students in schools, repeated measures): keep each cluster in one fold
  - Time-ordered data: train on the past, predict the future
- Leakage makes CV look great, and then the model falls apart on new data

---
level: 2
layout: section
---

# Implementing Cross Validation

## Data and code available [here](https://github.com/klintkanopka/lecture-slides/tree/main/slides/Courses/statistical-computing/lect-13/public)

---
level: 3
hideInToc: true
---

# Results: Who Has Ever Used Cocaine?

- Logistic regression on demographics and personality, $N = 1885$, 5-fold CV

| | Accuracy | Log loss | Brier score |
|---|---:|---:|---:|
| Baseline (always predict "no") | 0.551 | 0.688 | 0.247 |
| In-sample | 0.667 | 0.603 | 0.208 |
| 5-fold CV | 0.657 | 0.633 | 0.216 |

- The model clearly beats the baseline
- CV performance is a bit worse than in-sample on every metric, as expected
- The gap is small because a logistic regression with 22 coefficients on 1,885 rows barely overfits
  - More flexible models show a much bigger gap

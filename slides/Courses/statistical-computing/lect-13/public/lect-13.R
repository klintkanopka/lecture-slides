library(tidyverse)
library(see)
library(parallel)

# Run this script from the folder that contains drug_use_personality.csv
# (in RStudio/Positron: Session > Set Working Directory > To Source File Location)

set.seed(242424)

d <- read.csv('drug_use_personality.csv') |>
  select(
    id,
    gender,
    education,
    age,
    extraversion,
    openness,
    agreeableness,
    conscientiousness,
    impulsivity,
    neuroticism,
    sensation_seeking,
    cocaine_ever
  )

# Write the model once and reuse it, so the full fit and the CV fits can't drift apart
f <- cocaine_ever ~
  gender +
    education +
    age +
    extraversion +
    openness +
    agreeableness +
    conscientiousness +
    impulsivity +
    neuroticism +
    sensation_seeking

# Baseline: accuracy from always predicting the most common outcome
mean(d$cocaine_ever)
max(mean(d$cocaine_ever), 1 - mean(d$cocaine_ever))

# In-sample: fit on everything, evaluate on the same data
m <- glm(f, family = binomial, data = d)
summary(m)

d$p_hat_full <- predict(m, type = 'response')

mean(d$cocaine_ever == (d$p_hat_full > 0.5))

# k fold CV!

k <- 5
# Shuffle a balanced set of fold labels so every fold is (nearly) the same size
d$fold <- sample(rep(1:k, length.out = nrow(d)))
table(d$fold)
d$p_hat_k5 <- NA

for (i in 1:k) {
  m <- glm(f, family = binomial, data = d[d$fold != i, ])

  d$p_hat_k5[d$fold == i] <- predict(
    m,
    type = 'response',
    newdata = d[d$fold == i, ]
  )
}

mean(d$cocaine_ever == (d$p_hat_k5 > 0.5))

# Other out-of-sample metrics for a binary outcome
LogLoss <- function(y, p) -mean(y * log(p) + (1 - y) * log(1 - p))
Brier <- function(y, p) mean((y - p)^2)

LogLoss(d$cocaine_ever, d$p_hat_full)
LogLoss(d$cocaine_ever, d$p_hat_k5)
Brier(d$cocaine_ever, d$p_hat_full)
Brier(d$cocaine_ever, d$p_hat_k5)

ggplot(d, aes(x = p_hat_k5, y = p_hat_full)) +
  geom_point(alpha = 0.5) +
  geom_abline(
    intercept = 0,
    slope = 1,
    color = okabeito_colors(2)[2],
    lty = 2
  ) +
  theme_bw()

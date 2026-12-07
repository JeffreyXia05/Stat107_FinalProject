## add_discovery_info(df, raw_file)
### Adds each planet's discovery method from the raw NASA file (load_dataset()
### does not keep it). Rare methods are grouped as "Other".
### Input:  df with a pl_name column; raw_file, path to the raw PSCompPars CSV.
### Output: df with a new factor column method (Transit, Radial Velocity, Other).
add_discovery_info <- function(df,
                               raw_file = "../Data/Original/PSCompPars_2026.11.03_10.19.30.csv") {
  raw <- read.csv(raw_file, skip = 88)
  out <- merge(df, raw[, c("pl_name", "discoverymethod")],
               by = "pl_name", all.x = TRUE, sort = FALSE)
  out$method <- ifelse(out$discoverymethod %in% c("Transit", "Radial Velocity"),
                       out$discoverymethod, "Other")
  out$method <- factor(out$method, levels = c("Transit", "Radial Velocity", "Other"))
  return(out)
}


### bootstrap_hz_fraction(in_hz, n_boot = 5000, seed = 107)
### Resamples the planets with replacement many times and recomputes the share
### in the HZ each time.
### Input:  in_hz, logical vector (TRUE = in HZ); number of resamples; seed.
### Output: list with the resampled shares (boot) and the 95% interval (ci),
###         both in percent.
bootstrap_hz_fraction <- function(in_hz, n_boot = 5000, seed = 107) {
  set.seed(seed)
  boot <- replicate(n_boot, mean(sample(in_hz, replace = TRUE)))
  return(list(boot = 100 * boot, ci = 100 * quantile(boot, c(0.025, 0.975))))
}


### split_train_test(df, train_frac = 0.7, seed = 107)
### Randomly splits a data frame into a training set and a test set.
### Input:  df; share of rows used for training; seed.
### Output: list with $train and $test data frames.
split_train_test <- function(df, train_frac = 0.7, seed = 107) {
  set.seed(seed)
  idx <- sample(nrow(df), size = round(train_frac * nrow(df)))
  return(list(train = df[idx, ], test = df[-idx, ]))
}


### compute_auc(prob, truth)
### Area under the ROC curve: the chance that a random HZ planet gets a higher
### predicted probability than a random non-HZ planet (0.5 = guessing, 1 = perfect).
### Input:  predicted probabilities; logical true classes.
### Output: a single number.
compute_auc <- function(prob, truth) {
  r <- rank(prob)
  n_pos <- sum(truth)
  n_neg <- sum(!truth)
  return((sum(r[truth]) - n_pos * (n_pos + 1) / 2) / (n_pos * n_neg))
}


### roc_points(prob, truth)
### False and true positive rates at every probability cut-off.
### Input:  predicted probabilities; logical true classes.
### Output: data frame with columns fpr and tpr.
roc_points <- function(prob, truth) {
  cuts <- sort(unique(c(0, prob, 1)), decreasing = TRUE)
  data.frame(fpr = sapply(cuts, function(k) mean(prob[!truth] >= k)),
             tpr = sapply(cuts, function(k) mean(prob[truth]  >= k)))
}


### empirical_logit_table(x, truth, n_bins = 10)
### Linearity check for logistic regression: bins a numeric predictor and
### computes the observed log-odds of being in the HZ in each bin.
### Input:  numeric predictor; logical outcome; number of bins.
### Output: data frame with the mean x and the log-odds for each bin.
empirical_logit_table <- function(x, truth, n_bins = 10) {
  bins <- cut(x, breaks = unique(quantile(x, seq(0, 1, length.out = n_bins + 1))),
              include.lowest = TRUE)
  k <- tapply(truth, bins, sum)
  n <- tapply(truth, bins, length)
  data.frame(x = tapply(x, bins, mean),
             log_odds = log((k + 0.5) / (n - k + 0.5)))   # +0.5 avoids log(0)
}


### simulate_random_systems(in_hz, n_planets = 8, n_sim = 10000, seed = 107)
### Builds fake 8-planet "solar systems" by drawing planets at random from the
### catalogue, and counts the HZ planets in each.
### Input:  in_hz, logical vector (one per planet); planets per system;
###         number of systems; seed.
### Output: integer vector with the HZ count of each fake system.
simulate_random_systems <- function(in_hz, n_planets = 8, n_sim = 10000, seed = 107) {
  set.seed(seed)
  return(replicate(n_sim, sum(sample(in_hz, n_planets))))
}


### plot_hz_by_method(df)
### Bar chart of the share of planets in the HZ for each discovery method,
### with exact binomial 95% confidence intervals.
### Input:  df with columns pl_insol and method.
### Output: draws the plot (no return value).
plot_hz_by_method <- function(df) {
  df    <- df[!is.na(df$pl_insol), ]
  in_hz <- classify_habitable_zone(df$pl_insol) == "Habitable zone"
  k  <- tapply(in_hz, df$method, sum)
  n  <- tapply(in_hz, df$method, length)
  ci <- sapply(seq_along(k), function(i) binom.test(k[i], n[i])$conf.int)
  bp <- barplot(100 * k / n, col = c("grey60", "darkorange", "purple"),
                ylim = c(0, 100 * max(ci) * 1.15),
                names.arg = paste0(names(k), "\n(n = ", n, ")"),
                ylab = "Planets in the HZ (%)",
                main = "Share of planets in the HZ by discovery method")
  arrows(bp, 100 * ci[1, ], bp, 100 * ci[2, ], angle = 90, code = 3, length = 0.08)
}


### plot_roc(roc_list, auc)
### ROC curves for one or more models, with each AUC in the legend.
### Input:  named list of roc_points() outputs; named vector of AUCs.
### Output: draws the plot (no return value).
plot_roc <- function(roc_list, auc) {
  cols <- c("navy", "firebrick")[seq_along(roc_list)]
  plot(NULL, xlim = c(0, 1), ylim = c(0, 1),
       xlab = "False positive rate", ylab = "True positive rate",
       main = "ROC curves on the test set")
  abline(0, 1, lty = 3, col = "grey50")
  for (i in seq_along(roc_list)) {
    lines(roc_list[[i]]$fpr, roc_list[[i]]$tpr, col = cols[i], lwd = 2, type = "s")
  }
  legend("bottomright", bty = "n", lwd = 2, col = cols,
         legend = paste0(names(roc_list), " (AUC = ", round(auc, 3), ")"))
}


### plot_system_simulation(sim_counts, observed)
### Bar chart of HZ counts in the simulated 8-planet systems, with counts at
### least as high as our solar system's shown in red.
### Input:  output of simulate_random_systems(); our solar system's HZ count.
### Output: draws the plot (no return value).
plot_system_simulation <- function(sim_counts, observed) {
  tab <- table(factor(sim_counts, levels = 0:max(c(sim_counts, observed))))
  barplot(100 * tab / length(sim_counts),
          col = ifelse(as.numeric(names(tab)) >= observed, "firebrick", "grey70"),
          xlab = "Number of HZ planets in a random 8-planet system",
          ylab = "Share of simulations (%)",
          main = "10,000 random 8-planet systems from the catalogue")
  legend("topright", bty = "n", fill = c("grey70", "firebrick"),
         legend = c("Fewer than our solar system", "As many as ours or more"))
}

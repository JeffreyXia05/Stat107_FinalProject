### Functions for the Kruskal-Wallis test of planet radius across habitable-zone classes.
### Question: do planets that are too cold, in the habitable zone, and too hot differ in size?
### Requires classify_habitable_zone() from 10_funct_HabitableZoneAnalysis.R.


### prepare_kw_data(df)
### Input:  df, the planet data frame (needs columns pl_name, pl_insol, pl_rade).
### Output: a data frame with one row per planet that has BOTH insolation and radius,
###         plus a factor column hz_class (Too cold / Habitable zone / Too hot).
prepare_kw_data <- function(df) {
  keep <- !is.na(df$pl_insol) & !is.na(df$pl_rade)
  out  <- df[keep, c("pl_name", "pl_insol", "pl_rade")]
  out$hz_class <- droplevels(classify_habitable_zone(out$pl_insol))
  rownames(out) <- NULL
  return(out)
}


### group_radius_summary(kw_df)
### Input:  kw_df from prepare_kw_data().
### Output: a data frame with, for each class, the number of planets, the median
###         radius, the quartiles, and the mean rank used by the Kruskal-Wallis test.
group_radius_summary <- function(kw_df) {
  ranks <- rank(kw_df$pl_rade)   # ranks over all planets together (ties get average rank)
  rows  <- lapply(levels(kw_df$hz_class), function(k) {
    in_k <- kw_df$hz_class == k
    x    <- kw_df$pl_rade[in_k]
    data.frame(class         = k,
               n             = length(x),
               q1_radius     = unname(quantile(x, 0.25)),
               median_radius = median(x),
               q3_radius     = unname(quantile(x, 0.75)),
               mean_rank     = mean(ranks[in_k]))
  })
  return(do.call(rbind, rows))
}


### kruskal_radius_test(kw_df)
### Input:  kw_df from prepare_kw_data().
### Output: a one-row data frame with the H statistic, degrees of freedom, p-value,
###         and the effect size epsilon-squared = H / (n - 1), which runs from 0
###         (class explains none of the ranking) to 1 (class explains all of it).
kruskal_radius_test <- function(kw_df) {
  kw <- kruskal.test(pl_rade ~ hz_class, data = kw_df)
  n  <- nrow(kw_df)
  data.frame(H               = unname(kw$statistic),
             df              = unname(kw$parameter),
             p_value         = kw$p.value,
             n               = n,
             epsilon_squared = unname(kw$statistic) / (n - 1))
}


### permutation_kw_test(kw_df, n_perm = 2000, seed = 107)
### Checks the chi-square approximation behind kruskal.test(). The class labels are
### shuffled n_perm times; each time H is recomputed. If class has no link to size,
### the real H should look like a typical shuffled H.
### Input:  kw_df from prepare_kw_data(); number of shuffles; random seed.
### Output: a list with the observed H, the vector of shuffled H values, and the
###         permutation p-value (share of shuffles with H at least as large, with +1
###         added to top and bottom so it is never exactly 0).
permutation_kw_test <- function(kw_df, n_perm = 2000, seed = 107) {
  set.seed(seed)
  h_obs  <- unname(kruskal.test(pl_rade ~ hz_class, data = kw_df)$statistic)
  h_perm <- replicate(n_perm, {
    shuffled <- sample(kw_df$hz_class)
    unname(kruskal.test(kw_df$pl_rade, shuffled)$statistic)
  })
  p_perm <- (sum(h_perm >= h_obs) + 1) / (n_perm + 1)
  return(list(h_obs = h_obs, h_perm = h_perm, p_value = p_perm, n_perm = n_perm))
}


### pairwise_radius_tests(kw_df)
### Follow-up after a significant Kruskal-Wallis test: which pairs of classes differ?
### Runs a Wilcoxon rank-sum test for each pair, with Holm's correction because
### three tests are run at once.
### Input:  kw_df from prepare_kw_data().
### Output: a data frame with one row per pair: the two medians, the Holm-adjusted
###         p-value, and the probability that a random planet from the first class
###         is larger than one from the second (0.5 = no difference).
pairwise_radius_tests <- function(kw_df) {
  pw      <- pairwise.wilcox.test(kw_df$pl_rade, kw_df$hz_class,
                                  p.adjust.method = "holm", exact = FALSE)
  classes <- levels(kw_df$hz_class)
  pairs   <- combn(classes, 2)
  rows <- lapply(seq_len(ncol(pairs)), function(j) {
    a <- pairs[1, j]
    b <- pairs[2, j]
    x <- kw_df$pl_rade[kw_df$hz_class == a]
    y <- kw_df$pl_rade[kw_df$hz_class == b]
    # P(X > Y) + 0.5 * P(X = Y), computed from the Wilcoxon W statistic
    w <- unname(wilcox.test(x, y, exact = FALSE)$statistic)
    p_adj <- if (!is.na(pw$p.value[b, a])) pw$p.value[b, a] else pw$p.value[a, b]
    data.frame(class_1      = a,
               class_2      = b,
               median_1     = median(x),
               median_2     = median(y),
               p_holm       = p_adj,
               prob_1_larger = w / (length(x) * length(y)))
  })
  return(do.call(rbind, rows))
}


### plot_radius_ecdf(kw_df)
### Assumption check. Kruskal-Wallis can be read as a test of medians only if the
### groups have distributions of similar shape. This plots the empirical cumulative
### distribution of radius (log scale) for each class so the shapes can be compared.
### Input:  kw_df from prepare_kw_data().
### Output: draws the plot (no return value).
plot_radius_ecdf <- function(kw_df) {
  classes <- levels(kw_df$hz_class)
  colors  <- c("steelblue", "forestgreen", "firebrick")[seq_along(classes)]
  plot(NULL, log = "x",
       xlim = range(kw_df$pl_rade), ylim = c(0, 1),
       xlab = "Planet radius (Earth = 1, log scale)",
       ylab = "Share of planets at or below this radius",
       main = "Cumulative distribution of planet radius by class")
  for (i in seq_along(classes)) {
    x <- sort(kw_df$pl_rade[kw_df$hz_class == classes[i]])
    lines(x, seq_along(x) / length(x), type = "s", col = colors[i], lwd = 2)
  }
  abline(v = c(0.5, 1.5), lty = 2, col = "grey40")
  legend("bottomright", bty = "n", lwd = 2, col = colors, legend = classes)
}


### plot_permutation_null(perm)
### Draws the histogram of shuffled H values with the chi-square(2) curve that
### kruskal.test() uses for its p-value. If the curve matches the bars, the
### chi-square approximation is trustworthy. The observed H is far off the right
### edge, so it is reported in the legend instead of drawn.
### Input:  perm, the list returned by permutation_kw_test().
### Output: draws the plot (no return value).
plot_permutation_null <- function(perm) {
  hist(perm$h_perm, breaks = 40, freq = FALSE, col = "grey80", border = "white",
       xlab = "Kruskal-Wallis H when class labels are shuffled",
       main = paste0("H from ", perm$n_perm, " shuffles of the class labels"))
  curve(dchisq(x, df = 2), add = TRUE, col = "navy", lwd = 2)
  legend("topright", bty = "n",
         legend = c("Chi-square, 2 df (used by kruskal.test)",
                    paste0("Largest shuffled H = ", round(max(perm$h_perm), 1)),
                    paste0("Observed H = ", round(perm$h_obs, 1), " (off the chart)")),
         lwd = c(2, NA, NA), col = c("navy", NA, NA))
}

### Habitable-zone insolation limits (Earth = 1).
HZ_LOWER <- 0.35
HZ_UPPER <- 1.75

### classify_habitable_zone(insolation)
### Input:  numeric vector of insolation values.
### Output: factor: Too cold, Habitable zone, Too hot, or Unknown (if NA).
classify_habitable_zone <- function(insolation) {
  cls <- ifelse(is.na(insolation), "Unknown",
         ifelse(insolation < HZ_LOWER, "Too cold",
         ifelse(insolation > HZ_UPPER, "Too hot", "Habitable zone")))
  return(factor(cls, levels = c("Too cold", "Habitable zone", "Too hot", "Unknown")))
}

### summarize_habitable_zone(df)
### Input:  df with column pl_insol.
### Output: data frame with the count and percentage of planets in each class.
summarize_habitable_zone <- function(df) {
  cls     <- classify_habitable_zone(df$pl_insol)
  counts  <- table(cls)
  n_known <- sum(cls != "Unknown")

  out <- data.frame(class = names(counts), n = as.integer(counts))
  out$pct_of_all   <- round(100 * out$n / nrow(df), 1)
  out$pct_of_known <- ifelse(out$class == "Unknown", NA,
                             round(100 * out$n / n_known, 1))
  return(out)
}

### numeric_summary(df, cols)
### Input:  df and a character vector of numeric column names.
### Output: data frame with n, missing, min, quartiles, mean and max for each column.
numeric_summary <- function(df, cols) {
  rows <- lapply(cols, function(col) {
    x <- df[[col]]
    data.frame(variable = col,
               n        = sum(!is.na(x)),
               missing  = sum(is.na(x)),
               min      = min(x, na.rm = TRUE),
               q1       = quantile(x, 0.25, na.rm = TRUE),
               median   = median(x, na.rm = TRUE),
               mean     = mean(x, na.rm = TRUE),
               q3       = quantile(x, 0.75, na.rm = TRUE),
               max      = max(x, na.rm = TRUE))
  })
  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  return(out)
}

### plot_insolation_histogram(df)
### Input:  df with column pl_insol.
### Output: draws a histogram of log10 insolation with the habitable zone shaded.
plot_insolation_histogram <- function(df) {
  x <- log10(df$pl_insol[!is.na(df$pl_insol) & df$pl_insol > 0])
  hist(x, breaks = 60, col = "grey80", border = "white",
       xlab = "log10(Insolation)   (Earth = 0)",
       main = "Distribution of insolation for confirmed exoplanets")
  rect(log10(HZ_LOWER), 0, log10(HZ_UPPER), 1e6,
       col = adjustcolor("forestgreen", 0.3), border = NA)
  abline(v = 0, col = "blue", lty = 2, lwd = 2)
  legend("topright", bty = "n",
         legend = c("Habitable zone", "Earth"),
         fill = c(adjustcolor("forestgreen", 0.3), NA),
         border = c("black", NA),
         lty = c(NA, 2), col = c(NA, "blue"))
}

### plot_radius_density(df)
### Input:  df with columns pl_insol and pl_rade.
### Output: draws density curves of log10 radius for each habitable-zone class.
plot_radius_density <- function(df) {
  cls     <- classify_habitable_zone(df$pl_insol)
  classes <- c("Too cold", "Habitable zone", "Too hot")
  colors  <- c("steelblue", "forestgreen", "firebrick")
  dens    <- lapply(classes, function(k)
    density(log10(df$pl_rade[cls == k & !is.na(df$pl_rade)]), bw = 0.1))
  plot(NULL, xlim = range(sapply(dens, function(d) range(d$x))),
       ylim = c(0, max(sapply(dens, function(d) max(d$y)))),
       xlab = "log10(Planet radius)   (Earth = 0)", ylab = "Density",
       main = "Planet size by habitable-zone class")
  for (i in seq_along(dens)) lines(dens[[i]], col = colors[i], lwd = 2)
  abline(v = log10(c(0.5, 1.5)), lty = 2, col = "grey40")
  legend("topright", bty = "n", lwd = 2, col = colors, legend = classes)
}

### plot_radius_boxplot(df)
### Input:  df with columns pl_insol and pl_rade.
### Output: draws box plots of radius for each habitable-zone class.
plot_radius_boxplot <- function(df) {
  cls  <- classify_habitable_zone(df$pl_insol)
  keep <- cls != "Unknown" & !is.na(df$pl_rade)
  boxplot(df$pl_rade[keep] ~ droplevels(cls[keep]), log = "y",
          col = c("steelblue", "forestgreen", "firebrick"),
          xlab = "Habitable-zone class", ylab = "Planet radius (Earth = 1, log scale)",
          main = "Planet radius by habitable-zone class")
  abline(h = 1, col = "blue", lty = 2, lwd = 2)
  rect(0, 0.5, 4, 1.5, col = adjustcolor("grey50", 0.15), border = NA)
  legend("topleft", bty = "n",
         legend = c("Earth (radius = 1)", "Earth-size range (0.5 - 1.5)"),
         lty = c(2, NA), lwd = c(2, NA), col = c("blue", NA),
         fill = c(NA, adjustcolor("grey50", 0.15)), border = c(NA, "black"))
}

### plot_hz_counts(hz_counts)
### Input:  data frame with columns Category and Percentage (inside/outside the HZ).
### Output: draws a bar chart of the percentage of planets inside and outside the HZ.
plot_hz_counts <- function(hz_counts) {
  barplot(hz_counts$Percentage, names.arg = hz_counts$Category,
          main = "Planets Inside and Outside the Habitable Zone",
          xlab = "Planet Category", ylab = "Percentage of Planets (%)",
          ylim = c(0, 100), las = 1)
}

### plot_size_counts(size_counts)
### Input:  data frame with columns Size_Category and Count.
### Output: draws a bar chart of the number of planets in each size category.
plot_size_counts <- function(size_counts) {
  labels <- sub(" than ", " than\n", size_counts$Size_Category)
  barplot(size_counts$Count, names.arg = labels,
          main = "Distribution of Exoplanet Sizes",
          ylab = "Number of Planets", las = 1, cex.names = 0.8,
          ylim = c(0, max(size_counts$Count) * 1.1))
}

### plot_hz_comparison(hz_comparison)
### Input:  data frame with columns Inside_HZ and Outside_HZ (medians of radius,
###         mass, equilibrium temperature and host star temperature, in that order).
### Output: draws four bar charts comparing the medians inside and outside the HZ.
plot_hz_comparison <- function(hz_comparison) {
  old_par <- par(mfrow = c(2, 2), mar = c(2.5, 4.5, 2.5, 1))
  on.exit(par(old_par))
  titles <- c("Median Planet Radius", "Median Planet Mass",
              "Median Equilibrium Temperature", "Median Host Star Temperature")
  ylabs  <- c("Radius (Earth Radii)", "Mass (Earth Masses)",
              "Temperature (K)", "Temperature (K)")
  for (i in 1:4) {
    barplot(c(hz_comparison$Inside_HZ[i], hz_comparison$Outside_HZ[i]),
            names.arg = c("Inside HZ", "Outside HZ"),
            main = titles[i], ylab = ylabs[i])
  }
}

### plot_insolation_bands(insolation_counts)
### Input:  data frame with columns Insolation_Range and Count (HZ planets only).
### Output: draws a bar chart of HZ planets in each insolation band.
plot_insolation_bands <- function(insolation_counts) {
  barplot(insolation_counts$Count, names.arg = insolation_counts$Insolation_Range,
          main = "Insolation Distribution Within the Habitable Zone",
          xlab = "Insolation Category", ylab = "Number of Planets", las = 1)
}

### plot_measurement_availability(measurement_availability)
### Input:  data frame with columns Variable, Available and Missing.
### Output: draws a stacked bar chart of available and missing values per variable.
plot_measurement_availability <- function(measurement_availability) {
  old_par <- par(mar = c(6, 4.5, 3, 1))
  on.exit(par(old_par))
  barplot(rbind(measurement_availability$Available, measurement_availability$Missing),
          names.arg = measurement_availability$Variable,
          main = "Available and Missing Measurements",
          ylab = "Number of Planets", col = c("steelblue", "gray"),
          ylim = c(0, 8000),
          legend.text = c("Available", "Missing"),
          args.legend = list(x = "top", horiz = TRUE, bty = "n"),
          las = 2, cex.names = 0.8)
}

### save_plot_png(plot_fun, df, file_name, width = 1400, height = 900)
### Input:  a plotting function, the data to pass to it, a file name, and the
###         image size in pixels (smaller sizes are for figures shown side by side).
### Output: saves the plot as a PNG in figures/ (no return value).
save_plot_png <- function(plot_fun, df, file_name, width = 1400, height = 900) {
  dir.create("../figures", showWarnings = FALSE)
  png(file.path("../figures", file_name), width = width, height = height, res = 150)
  plot_fun(df)
  dev.off()
}
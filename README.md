# Stat107_FinalProject

**Question:** Of all confirmed exoplanets, how many orbit within their star's habitable zone, and how do they compare to Earth?

We use the NASA Exoplanet Archive's *Planetary Systems Composite Parameters* (PSCompPars) table. A planet is counted as in the habitable zone if its insolation (energy received from its star, Earth = 1) is between **0.35 and 1.75**. It is counted as Earth-sized if its radius is between **0.5 and 1.5** Earth radii. All code uses base R only.

---

## Project structure

```
Stat107_FinalProject/
├── Stat107_FinalProject.Rproj   RStudio project file (open this first)
├── README.md
├── Data/
│   ├── Original/                raw download from NASA (never edited)
│   └── Cleaned/                 cleaned data sets and summary tables (generated)
├── R/                           functions (.R) and analysis notebooks (.Rmd)
├── figures/                     plots used in the report
└── Reports/
    └── FinalReport.Rmd          the final write-up
```

### Data

| File | Role |
|---|---|
| `Data/Original/PSCompPars_2026.11.03_10.19.30.csv` | Raw PSCompPars table downloaded from the [NASA Exoplanet Archive](https://exoplanetarchive.ipac.caltech.edu) on 2026-11-03. One row per confirmed planet (6,451 planets). The first 88 lines are header comments describing the columns. |
| `Data/Cleaned/habitable_zone_clean.csv` | Planet name, host star, insolation and radius. Written by `08_DataCleaning.Rmd`. |
| `Data/Cleaned/density_clean.csv` | Name, host, insolation, mass, radius, plus computed density and surface gravity. Written by `08_DataCleaning.Rmd`. |
| `Data/Cleaned/hz_summary.csv` | Count and percentage of planets that are too cold, in the habitable zone, too hot, or unknown. Written by `16_DataAnalysis.Rmd`. |
| `Data/Cleaned/hz_candidates.csv` | Planets that are both in the habitable zone and Earth-sized. Written by `16_DataAnalysis.Rmd`. |
| `Data/Cleaned/numeric_summary.csv` | Min, quartiles, mean and max of the main variables. Written by `16_DataAnalysis.Rmd`. |
| `Data/Cleaned/hz_vs_earth.csv` | Median insolation, radius, mass, density and equilibrium temperature of habitable-zone planets vs. Earth. Written by `16_DataAnalysis.Rmd`. |
| `Data/Cleaned/candidates_vs_earth.csv` | Median measurements of the 27 Earth-sized habitable-zone planets vs. Earth. Written by `16_DataAnalysis.Rmd`. |
| `Data/Cleaned/hz_sensitivity.csv` | Habitable-zone counts under the main (0.35-1.75), narrower (0.5-1.5) and wider (0.2-2.0) insolation ranges. Written by `16_DataAnalysis.Rmd`. |
| `Data/Cleaned/hz_inside_outside.csv` | Count and percentage of planets inside and outside the habitable zone. Written by `16_DataAnalysis.Rmd`. |
| `Data/Cleaned/size_categories.csv` | Planets smaller than, within, and larger than the Earth-size range. Written by `16_DataAnalysis.Rmd`. |
| `Data/Cleaned/hz_inside_outside_medians.csv` | Median radius, mass, equilibrium temperature and host star temperature inside vs. outside the habitable zone. Written by `16_DataAnalysis.Rmd`. |
| `Data/Cleaned/hz_insolation_bands.csv` | Habitable-zone planets split into lower-energy, Earth-like and higher-energy insolation bands. Written by `16_DataAnalysis.Rmd`. |
| `Data/Cleaned/measurement_availability.csv` | Number of available and missing values for each variable. Written by `16_DataAnalysis.Rmd`. |
| `Data/Cleaned/kw_group_summary.csv` | Planet count, radius quartiles and mean rank for each habitable-zone class. Written by `18_KruskalWallisTest.Rmd`. |
| `Data/Cleaned/kw_test_result.csv` | Kruskal-Wallis H statistic, degrees of freedom, p-value and effect size. Written by `18_KruskalWallisTest.Rmd`. |
| `Data/Cleaned/kw_pairwise.csv` | Pairwise Wilcoxon tests between classes (Holm-adjusted). Written by `18_KruskalWallisTest.Rmd`. |

Variables kept from the raw data: `pl_name` (planet name), `hostname` (star name), `pl_insol` (insolation, Earth = 1), `pl_orbsmax` (orbital distance, AU), `pl_rade` (radius, Earth = 1), `pl_bmasse` (mass, Earth = 1), `pl_eqt` (equilibrium temperature, K), `st_teff` (host star temperature, K).

### Code: functions (`R/*.R`)

Each file defines one or more functions. None of them run anything by themselves.

| File | Role |
|---|---|
| `00_requirements.R` | Notes that no outside packages are needed, and sources all the core function files below so each notebook only needs one `source()` line. |
| `00_funct_CheckHabitableZone.R` | `check_habitable(df)` returns TRUE/FALSE for each planet with insolation between 0.35 and 1.75. |
| `01_funct_FindDensity.R` | `find_density(df)` adds a `pl_density` column (g/cm³) computed from mass and radius. |
| `02_funct_FindGravity.R` | `find_gravity(df)` adds a `pl_gravity` column computed from mass and radius. |
| `03_funct_PlottingDensity_Insolation.R` | `plot_density_energy(df)` draws a scatter plot of density vs. insolation with the habitable zone and Earth's density marked. |
| `04_funct_PlottingSize_Insolation.R` | `plot_size_energy(df)` draws a scatter plot of radius vs. insolation and highlights Earth-sized, habitable-zone planets. |
| `05_funct_CheckingSizeRelativeToEarth.R` | `relative_size_to_earth(df)` returns TRUE/FALSE for each planet with radius between 0.5 and 1.5 Earth radii. |
| `06_funct_RemoveNARows.R` | `remove_na(df)` drops rows with any missing value. |
| `07_funct_Size_Insolation_Comparisons.R` | `size_energy_comparisons(df)` returns TRUE for planets that are both in the habitable zone and Earth-sized. |
| `09_funct_LoadDataSet.R` | `load_dataset()` reads the raw CSV and keeps the 8 columns listed above. |
| `10_funct_HabitableZoneAnalysis.R` | Analysis helpers: classify planets as too cold, habitable zone or too hot, build summary tables, draw the insolation histogram, radius density plot, radius box plot and the bar charts in `16_DataAnalysis.Rmd`, and save plots as PNG files with `save_plot_png()`. |
| `11_funct_KruskalWallis.R` | Kruskal-Wallis test of planet radius across habitable-zone classes: data preparation, group summaries, the test with effect size, a permutation check, pairwise Wilcoxon follow-ups, and the two assumption-check plots. |
| `15_save_load_envi.R` | `save_Rdata()` saves the workspace to `12_SavingData.RData`. |
| `20_funct_StatisticalAnalysis.R` | Statistical analysis helpers: adds each planet's discovery method from the raw data, bootstrap confidence interval for the habitable-zone share, train/test split, AUC and ROC curve, linearity check for logistic regression, simulation of random 8-planet systems, and the plots for these. |

### Code: notebooks (`R/*.Rmd`)

| File | Role |
|---|---|
| `08_DataCleaning.Rmd` | **Run first.** Loads the raw data, writes the two cleaned CSVs, adds density and gravity, and saves everything to `12_SavingData.RData`. |
| `14_DataVisualization.Rmd` | Draws the radius-vs-insolation and density-vs-insolation scatter plots and saves them to `figures/`. |
| `16_DataAnalysis.Rmd` | Main analysis: habitable-zone counts (Table 1), Earth-sized HZ candidates (Table 2), comparisons with Earth (Tables 3, 4 and 8), sensitivity analysis (Table 5), size and insolation breakdowns (Tables 6, 7 and 9), data availability (Table 10), numerical summary, and their plots. Saves tables to `Data/Cleaned/`, plots to `figures/`, and results to `17_AnalysisResults.RData`. |
| `18_KruskalWallisTest.Rmd` | Hypothesis test: do planets that are too cold, in the habitable zone and too hot differ in size? Runs the Kruskal-Wallis test, checks its assumptions, confirms the p-value with a permutation test, and runs pairwise follow-ups. Saves tables to `Data/Cleaned/`, plots to `figures/`, and results to `19_KruskalWallisResults.RData`. |
| `21_StatisticalAnalysis.Rmd` | Statistical analysis: binomial and bootstrap 95% confidence intervals for the 5.0% habitable-zone share, a chi-square test of habitable-zone status vs. discovery method, a logistic regression (star temperature + discovery method) evaluated on a 70/30 train/test split with AUC and a linearity check, and a simulation testing whether our solar system's 2 habitable-zone planets out of 8 is unusual. Saves plots to `figures/` and results to `22_ModelResults.RData`. |

### Saved R workspaces (generated)

| File | Role |
|---|---|
| `R/12_SavingData.RData` | Planet data frame (`usablePlanets`) plus all functions, saved by `08_DataCleaning.Rmd` and loaded by later notebooks. |
| `R/17_AnalysisResults.RData` | All summary tables from `16_DataAnalysis.Rmd`. |
| `R/19_KruskalWallisResults.RData` | Kruskal-Wallis results from `18_KruskalWallisTest.Rmd`. |
| `R/22_ModelResults.RData` | Confidence interval, chi-square test, logistic regression models, AUCs and simulation results from `21_StatisticalAnalysis.Rmd`. |

### Figures (`figures/`)

Each figure is drawn by a function in an `.R` file and generated by running a notebook (`.Rmd`).

| Figure | What it shows | Generated by | Plotting function |
|---|---|---|---|
| `densityvinsolation.png` | Scatter plot of planet density vs. insolation, with the habitable zone (blue lines) and Earth's density (green line) marked. | `R/14_DataVisualization.Rmd` (`save-figures` chunk), saved automatically. | `plot_density_energy()` in `R/03_funct_PlottingDensity_Insolation.R` |
| `radiusVinsulation.png` | Scatter plot of planet radius vs. insolation. Planets that are both Earth-sized and in the habitable zone are highlighted in red. | `R/14_DataVisualization.Rmd` (`save-figures` chunk), saved automatically. | `plot_size_energy()` in `R/04_funct_PlottingSize_Insolation.R` |
| `hist_insolation.png` | Histogram of insolation (log scale) with the habitable zone shaded and Earth marked. | `R/16_DataAnalysis.Rmd` (`save-figures` chunk), saved automatically. | `plot_insolation_histogram()` in `R/10_funct_HabitableZoneAnalysis.R` |
| `density_radius.png` | Density plot of planet radius for planets that are too cold, in the habitable zone, and too hot. | `R/16_DataAnalysis.Rmd` (`save-figures` chunk), saved automatically. | `plot_radius_density()` in `R/10_funct_HabitableZoneAnalysis.R` |
| `hz_inside_outside.png` | Bar chart of the percentage of planets inside and outside the habitable zone. | `R/16_DataAnalysis.Rmd` (`save-figures` chunk), saved automatically. | `plot_hz_counts()` in `R/10_funct_HabitableZoneAnalysis.R` |
| `size_categories.png` | Bar chart of planets smaller than, within, and larger than the Earth-size range. | `R/16_DataAnalysis.Rmd` (`save-figures` chunk), saved automatically. | `plot_size_counts()` in `R/10_funct_HabitableZoneAnalysis.R` |
| `hz_comparison_medians.png` | Four bar charts of median radius, mass, equilibrium temperature and host star temperature inside vs. outside the habitable zone. | `R/16_DataAnalysis.Rmd` (`save-figures` chunk), saved automatically. | `plot_hz_comparison()` in `R/10_funct_HabitableZoneAnalysis.R` |
| `hz_insolation_bands.png` | Bar chart of habitable-zone planets in each insolation band. | `R/16_DataAnalysis.Rmd` (`save-figures` chunk), saved automatically. | `plot_insolation_bands()` in `R/10_funct_HabitableZoneAnalysis.R` |
| `measurement_availability.png` | Stacked bar chart of available and missing values for each variable. | `R/16_DataAnalysis.Rmd` (`save-figures` chunk), saved automatically. | `plot_measurement_availability()` in `R/10_funct_HabitableZoneAnalysis.R` |
| `boxplot_radius.png` | Box plot of planet radius for each habitable-zone class, with the Earth-size range shaded. | `R/16_DataAnalysis.Rmd` (`save-figures` chunk), saved automatically. | `plot_radius_boxplot()` in `R/10_funct_HabitableZoneAnalysis.R` |
| `kw_radius_ecdf.png` | Cumulative distribution of planet radius for each habitable-zone class (assumption check for the Kruskal-Wallis test). | `R/18_KruskalWallisTest.Rmd`, saved automatically. | `plot_radius_ecdf()` in `R/11_funct_KruskalWallis.R` |
| `kw_permutation_null.png` | Kruskal-Wallis H from 2,000 shuffles of the class labels, with the chi-square curve (checks the test's p-value). | `R/18_KruskalWallisTest.Rmd`, saved automatically. | `plot_permutation_null()` in `R/11_funct_KruskalWallis.R` |
| `hz_by_method.png` | Share of planets in the habitable zone for each discovery method, with 95% confidence intervals. | `R/21_StatisticalAnalysis.Rmd`, saved automatically. | `plot_hz_by_method()` in `R/20_funct_StatisticalAnalysis.R` |
| `roc_curves.png` | ROC curves on the test set for the two logistic regression models, with their AUCs. | `R/21_StatisticalAnalysis.Rmd`, saved automatically. | `plot_roc()` in `R/20_funct_StatisticalAnalysis.R` |
| `solar_system_simulation.png` | Number of habitable-zone planets in 10,000 random 8-planet systems, with counts at least as high as our solar system's highlighted. | `R/21_StatisticalAnalysis.Rmd`, saved automatically. | `plot_system_simulation()` in `R/20_funct_StatisticalAnalysis.R` |

`16_DataAnalysis.Rmd` also draws a bar chart of planet counts by habitable-zone class (`chart1` chunk). It appears only inside that notebook and is not saved to `figures/`.

The twelve images from `14`, `16` and `18` are used in `Reports/FinalReport.Rmd`. Most are saved at a smaller size (780 x 560 pixels) so that two can sit side by side in the report.

### Report

| File | Role |
|---|---|
| `Reports/FinalReport.Rmd` | Final report: abstract, introduction, executive summary, data, visualizations, analysis, conclusions and individual contributions. Knits to PDF (8 pages, no code shown) and uses the tables in `Data/Cleaned/` and the images in `figures/`. |

---

## How to reproduce our results

### 1. Install the software (one time)

1. Install **R** (version 4.x) from <https://cran.r-project.org>.
2. Install **RStudio Desktop** from <https://posit.co/download/rstudio-desktop>. It includes pandoc, which knitting needs.
3. In the RStudio Console, install the packages for knitting and PDF output:
   ```r
   install.packages(c("rmarkdown", "knitr", "tinytex"))
   tinytex::install_tinytex()
   ```
4. Restart RStudio.

### 2. Get the project

1. Clone the repository, or download it as a ZIP and unzip it:
   ```
   git clone https://github.com/JeffreyXia05/Stat107_FinalProject.git
   ```
2. Double-click **`Stat107_FinalProject.Rproj`** to open the project in RStudio.

### 3. Start from a clean session

1. Go to **Tools → Global Options → General**.
2. Uncheck **"Restore .RData into workspace at startup"**.
3. Set **"Save workspace to .RData on exit"** to **Never**.
4. Restart R with **Session → Restart R** (Ctrl+Shift+F10).

### 4. Run the notebooks in order

For each file below, in order: open it and press **Ctrl+Alt+R** (**Run → Run All**). This runs every chunk, shows tables and plots under each chunk in the editor, and writes the output files.

Always run the whole notebook, not single lines, because `08` saves the workspace that the later notebooks load.

| Step | File | What it produces |
|---|---|---|
| 1 | `R/08_DataCleaning.Rmd` | `Data/Cleaned/habitable_zone_clean.csv`, `Data/Cleaned/density_clean.csv`, `R/12_SavingData.RData` |
| 2 | `R/14_DataVisualization.Rmd` | `figures/radiusVinsulation.png`, `figures/densityvinsolation.png` |
| 3 | `R/16_DataAnalysis.Rmd` | summary tables in `Data/Cleaned/`, plots in `figures/`, `R/17_AnalysisResults.RData` |
| 4 | `R/18_KruskalWallisTest.Rmd` | Kruskal-Wallis tables in `Data/Cleaned/`, two plots in `figures/`, `R/19_KruskalWallisResults.RData` (takes about 15 seconds because of the permutation test) |
| 5 | `R/21_StatisticalAnalysis.Rmd` | three plots in `figures/`, `R/22_ModelResults.RData` |
| 6 | `Reports/FinalReport.Rmd` | press **Knit** (Ctrl+Shift+K) to build `Reports/FinalReport.pdf` from the tables and figures above |

### Troubleshooting

- **`cannot open file ...`**: the working directory is wrong. RStudio runs notebook chunks from the notebook's own folder by default. If this happens, check that **Tools → Global Options → R Markdown → "Evaluate chunks in directory"** is set to **Document**.
- **`object 'usablePlanets' not found`**: `R/12_SavingData.RData` is missing or empty. Run all of `08_DataCleaning.Rmd` again.
- **`LaTeX failed to compile`**: run `tinytex::install_tinytex()` and restart RStudio.

---

## Authors

- **Joseph Biehn**: data loading and cleaning, many of the helper functions, and the Earth comparison, sensitivity analysis and inside-vs-outside tables and charts in `16_DataAnalysis.Rmd`
- **Joshua Arevalo**: habitable-zone analysis functions (`10_funct_HabitableZoneAnalysis.R`), the main analysis notebook (`16_DataAnalysis.Rmd`), and the statistical analysis (`20_funct_StatisticalAnalysis.R`, `21_StatisticalAnalysis.Rmd`): confidence intervals, chi-square test, logistic regression with model evaluation, and the solar-system simulation
- **Jeffrey Xia**: Kruskal-Wallis test, permutation check and pairwise tests (`11_funct_KruskalWallis.R`, `18_KruskalWallisTest.Rmd`), bug fixes, visualizations, the report and README

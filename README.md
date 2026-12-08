# The Great Famine of 1770–72

[R scripts](scripts/), [figures](plots/) and [data](data/) for the **Climatology III poster** on the famine in Bern and the Czech Lands.

**Authors:** Silvia Hechenberger and Christian Wenger

## Data Availability

Figures 1–2 use the following ModE-RA monthly ensemble-mean NetCDF files ([Valler et al., 2023](https://doi.org/10.26050/WDCC/ModE-RA_s14203-18501)), provided in Climatology III:

- 2 m air temperature: `ModE-RA_ensmean_temp2_abs_1420-2009.nc`
- Total precipitation: `ModE-RA_ensmean_totprec_abs_1420-2009.nc`
- Sea-level pressure: `ModE-RA_ensmean_slp_abs_1420-2009.nc`

To request the files, [open an issue](https://github.com/chrigell/climatology_III/issues).

[Figure 3](plots/Figure_3_mortality.svg) and the [mortality data](data/Mortality_departure_pct.csv) are adapted from [Pfister and Brázdil (2006, Fig. 6)](https://doi.org/10.5194/cp-2-115-2006) and shared under [CC BY-NC-SA 2.5](https://creativecommons.org/licenses/by-nc-sa/2.5/).

## Usage

Download or clone this repository. In RStudio, set the working directory to the folder containing `README.md`.

**Figures 1–2 (climate):** Create an `inputs/` folder next to `README.md` and put the three NetCDF files listed above there, keeping their original filenames. The [analysis script](scripts/Famine_1770_Analysis.R) reads the files directly. From the repository folder, run these commands in the R console:

```r
install.packages(c("ncdf4", "maps", "fields"))  # first time only
setwd("inputs")
source("../scripts/Famine_1770_Analysis.R", encoding = "UTF-8")
setwd("..")
```

Find both figures in RStudio’s Plots pane and save them with **Export**. The rainfall anomalies are printed in the console.

**Figure 3 (mortality):** From the repository folder, run the [mortality script](scripts/Plot_Mortality.R) with `source("scripts/Plot_Mortality.R")`. No extra files or packages are needed. The SVG and CSV go to `results/`.

## Citation

Hechenberger, S. and Wenger, C. (2026) *The Great Famine of 1770–72: Why did the food crisis deepen in the Czech Lands while easing in Bern?* [R scripts, figures and mortality data]. Climatology III, University of Bern. [GitHub repository](https://github.com/chrigell/climatology_III).

## License and Disclaimer

The code is provided for academic and reproducibility purposes and accompanies a course poster. No warranty is provided regarding its suitability for other usage.

**AI use disclosure:** We used ChatGPT (GPT-6.2) and Claude (Sonnet 5.5) for help with the R code. We checked the scripts and their outputs and take responsibility for the final analysis.

<a href="https://github.com/chrigell/climatology_III">Code</a> © 2026 by Silvia Hechenberger and Christian Wenger is licensed under <a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a><img src="https://mirrors.creativecommons.org/presskit/icons/cc.svg" alt="" style="max-width: 1em;max-height:1em;margin-left: .2em;"><img src="https://mirrors.creativecommons.org/presskit/icons/by.svg" alt="" style="max-width: 1em;max-height:1em;margin-left: .2em;">

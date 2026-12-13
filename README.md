
<!-- README.md is generated from README.Rmd. Please edit that file -->

# glyvis <a href="https://glycoverse.github.io/glyvis/"><img src="man/figures/logo.png" align="right" height="138" /></a>

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![R-universe
version](https://glycoverse.r-universe.dev/glyvis/badges/version)](https://glycoverse.r-universe.dev/glyvis)
[![R-CMD-check](https://github.com/glycoverse/glyvis/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/glycoverse/glyvis/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/glycoverse/glyvis/graph/badge.svg)](https://app.codecov.io/gh/glycoverse/glyvis)
<!-- badges: end -->

Use `glyvis` to plot glycomics and glycoproteomics experiments and
fitted `glystats` results. Sample scores, abundance distributions,
clustered matrices and glycan summaries share a theme and colour
palette. Each plot is a [tidyplot](https://tidyplots.org/) that also
accepts ggplot2 layers.

## Installation

### Install glycoverse

We recommend installing the meta-package
[glycoverse](https://github.com/glycoverse/glycoverse), which includes
this package and other core glycoverse packages.

### Install glyvis alone

We recommend installing the latest release from
[R-universe](https://glycoverse.r-universe.dev/glyvis).

``` r
# install.packages("pak")
pak::repo_add(glycoverse = "https://glycoverse.r-universe.dev")
pak::pkg_install("glyvis")
```

To install from [GitHub](https://github.com/glycoverse/glyvis), request
the release tags of glyvis and its required Glycoverse dependencies
together.

``` r
pak::pkg_install(c(
  "glycoverse/glyrepr@*release",
  "glycoverse/glyexp@*release",
  "glycoverse/glyvis@*release"
))
```

For development and testing, install the current GitHub version.

``` r
pak::pkg_install("glycoverse/glyvis")
```

See the [Glycoverse installation
guide](https://github.com/glycoverse/glycoverse#installation) for
troubleshooting.

## Compare the same groups across plots

The examples use a glycoproteomics experiment from `glyexp`. A named
palette keeps the group colours consistent even when a subset omits a
group. Use `autoplot()` on a fitted result to reuse the analysis.

``` r
library(glyexp)
library(glyclean)
library(glystats)
library(glyvis)

set.seed(42)
x <- auto_clean(real_experiment)
groups <- c("H", "M", "Y", "C")
colours <- setNames(glyvis_palette(4), groups)

fit <- gly_pca(x)
autoplot(fit, label = TRUE, palette = colours)
```

<img src="man/figures/README-pca.svg" alt="PCA scores for twelve samples labelled by sample ID." width="360px" />

For four glycopeptides, show the individual measurements beside each
box. Use a common y scale to compare abundance across panels.

``` r
plot_boxplot(x[1:4, ], palette = colours, scales = "fixed")
```

<img src="man/figures/README-boxplot.svg" alt="Four glycopeptides with sample points beside each group median and quartiles." width="550px" />

The sample strip follows the column tree. Row standardisation uses a
separate colour scale centred at zero.

``` r
plot_heatmap(
  x[1:8, ],
  show_rownames = TRUE,
  annotation_col = "group",
  annotation_palette = colours
)
```

<img src="man/figures/README-heatmap.svg" alt="Clustered heatmap of eight glycopeptides with a sample group strip." width="640px" />

## Prepare a figure

Use `theme_glyvis()` and `glyvis_palette()` to match other ggplot2
panels. Set `width` and `height` in millimetres when creating a plot.
Export the complete figure, including axes and legends, with
`tidyplots::save_plot()` or specify page dimensions in
`ggplot2::ggsave()`.

-   [Get started with
    glyvis](https://glycoverse.github.io/glyvis/articles/glyvis.html)
-   [Plot settings and
    export](https://glycoverse.github.io/glyvis/reference/glyvis_plot_options.html)
-   [Function
    reference](https://glycoverse.github.io/glyvis/reference/index.html)

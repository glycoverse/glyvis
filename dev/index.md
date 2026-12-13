# glyvis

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
group. Use
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) on
a fitted result to reuse the analysis.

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

![PCA scores for twelve samples labelled by sample
ID.](reference/figures/README-pca.svg)

For four glycopeptides, show the individual measurements beside each
box. Use a common y scale to compare abundance across panels.

``` r

plot_boxplot(x[1:4, ], palette = colours, scales = "fixed")
```

![Four glycopeptides with sample points beside each group median and
quartiles.](reference/figures/README-boxplot.svg)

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

![Clustered heatmap of eight glycopeptides with a sample group
strip.](reference/figures/README-heatmap.svg)

## Prepare a figure

Use
[`theme_glyvis()`](https://glycoverse.github.io/glyvis/dev/reference/theme_glyvis.md)
and
[`glyvis_palette()`](https://glycoverse.github.io/glyvis/dev/reference/theme_glyvis.md)
to match other ggplot2 panels. Set `width` and `height` in millimetres
when creating a plot. Export the complete figure, including axes and
legends, with
[`tidyplots::save_plot()`](https://jbengler.github.io/tidyplots/reference/save_plot.html)
or specify page dimensions in
[`ggplot2::ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html).

- [Get started with
  glyvis](https://glycoverse.github.io/glyvis/articles/glyvis.html)
- [Plot settings and
  export](https://glycoverse.github.io/glyvis/reference/glyvis_plot_options.html)
- [Function
  reference](https://glycoverse.github.io/glyvis/reference/index.html)

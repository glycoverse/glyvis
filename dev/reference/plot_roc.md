# ROC plot

Draw ROC curves. Only two groups are allowed. At most 10 variables can
be plotted as curves. Currently supported data types:

- `glystats_roc_res`: Result from
  [`glystats::gly_roc()`](https://glycoverse.github.io/glystats/reference/gly_roc.html).

- `SummarizedExperiment`: A
  [`glyexp::GlycomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycomicSE.html),
  [`glyexp::GlycoproteomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycoproteomicSE.html),
  or other compatible container. ROC analysis is first performed using
  [`glystats::gly_roc()`](https://glycoverse.github.io/glystats/reference/gly_roc.html),
  then the result is plotted.

## Usage

``` r
plot_roc(
  x,
  ...,
  type = "roc",
  auc_cutoff = 0.5,
  top_n = NULL,
  show_auc = TRUE,
  show_ci = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL,
  stats_args = list()
)

# S3 method for class 'glystats_roc_res'
plot_roc(
  x,
  ...,
  type = "roc",
  auc_cutoff = 0.5,
  top_n = NULL,
  show_auc = TRUE,
  show_ci = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
)

# S3 method for class 'SummarizedExperiment'
plot_roc(
  x,
  ...,
  type = "roc",
  auc_cutoff = 0.5,
  stats_args = list(),
  top_n = NULL,
  show_auc = TRUE,
  show_ci = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
)
```

## Arguments

- x:

  An object to be plotted.

- ...:

  Must be empty. Supply plotting controls by their full argument names.

- type:

  The type of plot, one of "dotplot" or "roc". Default is "roc".

- auc_cutoff:

  The AUC cutoff. Default is 0.5.

- top_n:

  Number of variables to retain when `type = "dotplot"`. `NULL` retains
  all variables; a positive integer selects the largest AUC values. Does
  not affect ROC curves.

- show_auc:

  Include the supplied area under the curve in each curve's legend
  label. Defaults to `TRUE`.

- show_ci:

  Draw 95% confidence intervals on dot plots where both `auc_ci_low` and
  `auc_ci_high` are available. `NULL` draws intervals when there is at
  least 3 mm per variable. `TRUE` always draws supplied intervals and
  `FALSE` hides them. All estimates remain visible.

- title:

  Optional plot title. Long strings wrap to fit the plot width.

- width, height:

  Plot-area dimensions in millimetres, per panel for faceted boxplots.
  `NULL` selects a size for the plot type and data density. Use `NA` to
  fit the available device. Allow extra page space for axes, captions
  and legends.

- fontsize:

  Base text size in points. Defaults to 9.

- family:

  Font family. Defaults to `"sans"`.

- palette:

  A named colour vector maps groups to fixed colours across plots and
  subsets. Unnamed palettes follow factor order. `NULL` uses
  [`glyvis_palette()`](https://glycoverse.github.io/glyvis/dev/reference/theme_glyvis.md).
  Groups with the same factor levels keep their colours even when a
  level is absent. Blue and vermilion encode negative and positive
  effects. Standardized heatmaps and correlations use a zero-centred
  diverging scale. Unstandardized heatmaps use a sequential scale.
  Single-series plots use the first colour.

- stats_args:

  A list of keyword arguments to pass to
  [`glystats::gly_roc()`](https://glycoverse.github.io/glystats/reference/gly_roc.html).

## Value

A `tidyplot` object, also inheriting from `ggplot`.

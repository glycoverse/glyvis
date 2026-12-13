# Plots for Cox Proportional Hazards Model

Visualization for results from
[`glystats::gly_cox()`](https://glycoverse.github.io/glystats/reference/gly_cox.html)
(`glystats_cox_res` objects). Draw a dotchart for p-values.

## Usage

``` r
# S3 method for class 'glystats_cox_res'
autoplot(
  object,
  ...,
  p_cutoff = 0.05,
  p_col = "p_adj",
  top_n = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
)
```

## Arguments

- object:

  A `glystats_cox_res` object.

- ...:

  Must be empty. Supply plotting controls by their full argument names.

- p_cutoff:

  The p-value cutoff. Defaults to 0.05.

- p_col:

  The column name for p-value. Defaults to "p_adj". Can also be "p_val"
  (raw p-values without multiple testing correction).

- top_n:

  Number of variables to retain. `NULL` retains all variables; a
  positive integer selects the smallest plotted p-values. Dense plots
  show rank ticks in place of overlapping variable IDs.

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

## Value

A `tidyplot` object, also inheriting from `ggplot`.

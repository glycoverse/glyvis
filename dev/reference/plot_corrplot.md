# Correlation Plot

Draw a correlation matrix heatmap. Currently supported data types:

- `glystats_cor_res`: Result from
  [`glystats::gly_cor()`](https://glycoverse.github.io/glystats/reference/gly_cor.html).

- `SummarizedExperiment`: A
  [`glyexp::GlycomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycomicSE.html),
  [`glyexp::GlycoproteomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycoproteomicSE.html),
  or other compatible container. Correlation analysis is first performed
  using
  [`glystats::gly_cor()`](https://glycoverse.github.io/glystats/reference/gly_cor.html),
  then the result is plotted.

## Usage

``` r
plot_corrplot(
  x,
  ...,
  label = FALSE,
  digits = 2,
  triangle = "lower",
  show_names = NULL,
  na_col = "#C2C9CF",
  raster = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL,
  stats_args = list()
)

# S3 method for class 'glystats_cor_res'
plot_corrplot(
  x,
  ...,
  label = FALSE,
  digits = 2,
  triangle = "lower",
  show_names = NULL,
  na_col = "#C2C9CF",
  raster = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
)

# S3 method for class 'SummarizedExperiment'
plot_corrplot(
  x,
  ...,
  stats_args = list(),
  label = FALSE,
  digits = 2,
  triangle = "lower",
  show_names = NULL,
  na_col = "#C2C9CF",
  raster = NULL,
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

- label:

  Whether to display correlation coefficients in cells.

- digits:

  Number of decimal places for coefficient labels.

- triangle:

  Part of the matrix to display: `"lower"` (default), `"upper"`, or
  `"full"`. Colors always span -1 to 1.

- show_names:

  Show row and column IDs. `NULL` displays names for up to 40 variables.
  Only tick labels are hidden on larger matrices.

- na_col:

  Color for missing values.

- raster:

  Draw cells as a raster. `NULL` uses a raster above 10,000 cells. Set
  to `FALSE` for vector tiles at any size. Text and trees remain vector
  elements on vector devices.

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
  [`glystats::gly_cor()`](https://glycoverse.github.io/glystats/reference/gly_cor.html).

## Value

A `tidyplot` object, also inheriting from `ggplot`.

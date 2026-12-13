# OPLS-DA Plot

Draw a OPLS-DA scores plot. Currently supported data types:

- `glystats_oplsda_res`: Result from
  [`glystats::gly_oplsda()`](https://glycoverse.github.io/glystats/reference/gly_oplsda.html).

- `SummarizedExperiment`: A
  [`glyexp::GlycomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycomicSE.html),
  [`glyexp::GlycoproteomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycoproteomicSE.html),
  or other compatible container. OPLS-DA analysis is first performed
  using
  [`glystats::gly_oplsda()`](https://glycoverse.github.io/glystats/reference/gly_oplsda.html),
  then the result is plotted.

## Usage

``` r
plot_oplsda(
  x,
  ...,
  type = "scores",
  y_type = "o1",
  groups = NULL,
  group_col = NULL,
  label = FALSE,
  add_ellipse = FALSE,
  point_size = 2,
  alpha = 0.8,
  top_n = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL,
  stats_args = list()
)

# S3 method for class 'glystats_oplsda_res'
plot_oplsda(
  x,
  ...,
  type = "scores",
  y_type = "o1",
  groups = NULL,
  group_col = NULL,
  label = FALSE,
  add_ellipse = FALSE,
  point_size = 2,
  alpha = 0.8,
  top_n = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
)

# S3 method for class 'SummarizedExperiment'
plot_oplsda(
  x,
  ...,
  type = "scores",
  y_type = "o1",
  groups = NULL,
  group_col = NULL,
  stats_args = list(),
  label = FALSE,
  add_ellipse = FALSE,
  point_size = 2,
  alpha = 0.8,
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

- x:

  An object to be plotted.

- ...:

  Must be empty. Supply plotting controls by their full argument names.

- type:

  The type of plot, one of "loadings", "scores", "vip", "variance", or
  "s-plot". Defaults to "scores".

- y_type:

  What to plot on the y-axis when `type` is "scores" or "loadings".
  Either "p2" or "o1". Defaults to "o1".

- groups:

  A factor or character vector specifying group membership for each
  sample. If provided, the plot will be colored by group. Only
  applicable to "scores" and "loadings" types.

- group_col:

  A character string specifying where to find the group information. If
  the result was produced from a supported Glycoverse data container,
  sample information has already been added to the result. In this case,
  you can specify the column name in the sample information tibble to be
  used for coloring. If not provided, this function will try "group".

- label:

  Use `TRUE` to label points, `FALSE` (default) for no labels, or a
  character vector to label only specific IDs. Other points remain
  visible. Crowded labels can be omitted by ggrepel. For 2 to 12 labels,
  long IDs may be numbered in the panel with a key in the caption. The
  original IDs are preserved in the data.

- add_ellipse:

  Whether to add group ellipses to scores plots.

- point_size, alpha:

  Point size and opacity for scores and S-plots.

- top_n:

  Number of variables to retain in loadings or VIP plots. `NULL` retains
  all variables; a positive integer selects the largest squared loading
  norms or VIP scores, respectively.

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
  [`glystats::gly_oplsda()`](https://glycoverse.github.io/glystats/reference/gly_oplsda.html).

## Value

A `tidyplot` object, also inheriting from `ggplot`.

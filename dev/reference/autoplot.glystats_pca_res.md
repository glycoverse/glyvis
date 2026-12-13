# Plots for Principal Component Analysis (PCA)

Visualization for
[`glystats::gly_pca()`](https://glycoverse.github.io/glystats/reference/gly_pca.html)
results (`glystats_pca_res` object). Possible `type`s of plots:

- "screeplot": Scree plot to see the contribution of each PC.

- "individual" (default): Plot samples as individuals.

- "variables": Plot loadings for variables.

- "biplot": Biplot showing both samples and variables.

## Usage

``` r
# S3 method for class 'glystats_pca_res'
autoplot(
  object,
  ...,
  type = "individual",
  groups = NULL,
  group_col = NULL,
  axes = c(1L, 2L),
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

- object:

  A `glystats_pca_res` object.

- ...:

  Must be empty. Supply plotting controls by their full argument names.

- type:

  The type of plot, one of "screeplot", "individual", "variables", or
  "biplot".

- groups:

  A factor or character vector specifying group membership for each
  sample. If provided, the plot will be colored by group. Only
  applicable to "individual" and "biplot" types.

- group_col:

  A character string specifying where to find the group information. If
  the result was produced from a supported Glycoverse data container,
  sample information has already been added to the result. In this case,
  you can specify the column name in the sample information tibble to be
  used for coloring. If not provided, this function will try "group".

- axes:

  Integer vector selecting two distinct principal components.

- label:

  Use `TRUE` to label points, `FALSE` (default) for no labels, or a
  character vector to label only specific IDs. Other points remain
  visible. Crowded labels can be omitted by ggrepel. For 2 to 12 labels,
  long IDs may be numbered in the panel with a key in the caption. The
  original IDs are preserved in the data.

- add_ellipse:

  Whether to add group ellipses to individual and biplot scores.

- point_size, alpha:

  Point size and opacity for individual and biplot scores.

- top_n:

  Number of loading arrows to retain in variables and biplot views.
  `NULL` retains all arrows; a positive integer selects the largest
  squared loading norms. Biplots rescale arrows by a common display
  multiplier without changing scores or explained variance.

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

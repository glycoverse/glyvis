# Plots for Hierarchical Clustering

Draw a dendrogram on a tidyplots canvas.

## Usage

``` r
# S3 method for class 'glystats_hclust_res'
autoplot(
  object,
  ...,
  rotate = FALSE,
  labels = TRUE,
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

  A `glystats_hclust_res` object.

- ...:

  Must be empty. Supply plotting controls by their full argument names.

- rotate:

  Display the dendrogram horizontally.

- labels:

  Display leaf labels. The plot grows along the leaf axis up to 150 mm
  by default. Labels that still overlap are omitted. Increase `width`
  (or `height` for a horizontal tree) to fit more names.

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

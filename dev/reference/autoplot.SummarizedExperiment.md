# Plots for Glycoverse Data Containers

Visualization for
[`glyexp::GlycomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycomicSE.html),
[`glyexp::GlycoproteomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycoproteomicSE.html),
and other compatible `SummarizedExperiment` objects. `type = "heatmap"`
displays variables in rows and samples in columns. `type = "boxplot"`
compares sample groups within each variable.

## Usage

``` r
# S3 method for class 'SummarizedExperiment'
autoplot(
  object,
  ...,
  type = "heatmap",
  group_col = "group",
  log_transform = NULL,
  scale = "row",
  cluster_rows = TRUE,
  cluster_cols = TRUE,
  row_cluster_tree = TRUE,
  col_cluster_tree = TRUE,
  show_rownames = FALSE,
  show_colnames = NULL,
  annotation_col = NULL,
  annotation_palette = NULL,
  raster = NULL,
  na_col = "#C2C9CF",
  points = TRUE,
  point_position = "beside",
  ncol = NULL,
  label_width = 24,
  scales = "free_y",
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

  A supported Glycoverse data container.

- ...:

  Must be empty. Supply plotting controls by their full argument names.

- type:

  The type of plot, one of "heatmap" (default) or "boxplot".

- group_col:

  A character string specifying where to find the group information. It
  should be a column in the sample information tibble. Defaults to
  "group". Only applicable to "boxplot".

- log_transform:

  `NULL` (default) uses recorded abundance scale metadata: raw values
  are transformed with `log2(x + 1e-6)`, while already logged values are
  unchanged. `FALSE` always uses the supplied values unchanged. `TRUE`
  requests the same transformation for raw values, but warns and is
  ignored for already logged values. This argument must be named after
  `...`.

- scale:

  Standardize rows (`"row"`, the default), columns (`"column"`), or
  neither (`"none"`). Applied after and independently of
  `log_transform`.

- cluster_rows, cluster_cols:

  Whether to cluster rows or columns, or compatible `hclust` objects.
  Clustering controls the heatmap order.

- row_cluster_tree, col_cluster_tree:

  Whether to display the row or column clustering tree. Both default to
  `TRUE`. Hiding a tree preserves clustering order. No tree is drawn
  when clustering for that axis is disabled or cannot be computed.

- show_rownames:

  Whether to display row labels. Defaults to `FALSE`.

- show_colnames:

  Whether to display column labels. `NULL` displays them automatically
  for at most 40 samples.

- annotation_col:

  Optional column in `colData(x)` for a categorical sample strip. The
  strip follows the filtered and clustered sample order.

- annotation_palette:

  Optional colours for the sample strip. Name the colours by group to
  use the same assignments across figures.

- raster:

  Draw cells as a raster. `NULL` uses a raster above 10,000 cells. Set
  to `FALSE` for vector tiles at any size. Text and trees remain vector
  elements on vector devices.

- na_col:

  Color for missing values.

- points:

  Whether to show observations as jittered points. Boxes show medians
  and quartiles with 1.5-IQR whiskers. Outliers are drawn separately
  only when `points = FALSE`. Points use reproducible horizontal jitter.
  Missing observations are omitted from both layers.

- point_position:

  Draw observations `"beside"` each box (default) to keep the median
  visible, or `"overlay"` them on the box.

- ncol:

  Number of facet columns. `NULL` uses a near-square layout. The `width`
  and `height` arguments apply to each panel.

- label_width:

  Width used to wrap facet labels without truncation.

- scales:

  Facet axis scales, passed to
  [`ggplot2::facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html).
  Defaults to `"free_y"`; use `"fixed"` for comparisons across facets.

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

## Details

Heatmap options (`scale`, `cluster_rows`, `cluster_cols`,
`row_cluster_tree`, `col_cluster_tree`, `show_rownames`,
`show_colnames`, `annotation_col`, `annotation_palette`, `raster`,
`na_col`) apply only to `type = "heatmap"`. Boxplot options (`points`,
`point_position`, `ncol`, `label_width`, `scales`) apply only to
`type = "boxplot"`.

`fortify()` returns `.sample` and `.variable` axis identifiers and an
abundance `value` column. Ordinary `sample` and `variable` metadata are
retained. Conflicting annotation names receive numeric suffixes, with
sample metadata preceding variable metadata. Boxplot `group_col` always
selects the original column in
[`colData()`](https://rdrr.io/pkg/SummarizedExperiment/man/SummarizedExperiment-class.html).

## See also

[glyvis_abundance_scale](https://glycoverse.github.io/glyvis/dev/reference/glyvis_abundance_scale.md)
for scale metadata and compatibility rules.

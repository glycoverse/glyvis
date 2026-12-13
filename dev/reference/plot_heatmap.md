# Heatmap

Draw a heatmap from a
[`glyexp::GlycomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycomicSE.html),
[`glyexp::GlycoproteomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycoproteomicSE.html),
or other compatible `SummarizedExperiment`. Expression values use
scale-aware log transformation controlled by `log_transform`, followed
by optional row or column standardization. Before plotting,
zero-variance rows and columns are filtered out to ensure robust
clustering. Supplied `hclust` objects must match the retained rows or
columns, including their input order.

## Usage

``` r
plot_heatmap(
  x,
  ...,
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
  log_transform = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
)

# S3 method for class 'SummarizedExperiment'
plot_heatmap(
  x,
  ...,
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
  log_transform = NULL,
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

  A supported Glycoverse data container.

- ...:

  Must be empty. Supply plotting controls by their full argument names.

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

- log_transform:

  `NULL` (default) uses recorded abundance scale metadata: raw values
  are transformed with `log2(x + 1e-6)`, while already logged values are
  unchanged. `FALSE` always uses the supplied values unchanged. `TRUE`
  requests the same transformation for raw values, but warns and is
  ignored for already logged values. This argument must be named after
  `...`.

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

## See also

[glyvis_abundance_scale](https://glycoverse.github.io/glyvis/dev/reference/glyvis_abundance_scale.md)
for scale metadata and compatibility rules.

## Examples

``` r
mat <- matrix(c(1, 5, 3, 7, 4, 2, 3, 8, 5, 4, 2, 9), nrow = 3,
  dimnames = list(LETTERS[1:3], letters[1:4]))
se <- SummarizedExperiment::SummarizedExperiment(assays = list(mat))
plot_heatmap(se)

plot_heatmap(se, row_cluster_tree = FALSE, col_cluster_tree = FALSE)
```

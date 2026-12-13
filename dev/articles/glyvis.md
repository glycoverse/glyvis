# Get Started with glyvis

A set of figures is easier to compare when a colour always refers to the
same group. This example follows twelve samples from a glycoproteomics
experiment through a PCA, a set of boxplots and a clustered heatmap. The
sample names come from the experiment, and the group colours are set
once.

``` r

library(glyvis)
library(glyexp)
#> Warning: replacing previous import 'S4Arrays::makeNindexFromArrayViewport' by
#> 'DelayedArray::makeNindexFromArrayViewport' when loading 'SummarizedExperiment'
library(glyclean)
library(glystats)

set.seed(42)
x <- auto_clean(real_experiment)
group <- SummarizedExperiment::colData(x)$group
table(group)
#> group
#> H M Y C 
#> 3 3 3 3
colours <- setNames(glyvis_palette(nlevels(group)), levels(group))
```

## Label samples without dropping observations

`plot_pca(x)` runs a PCA. To draw several views of the same fit, run
[`gly_pca()`](https://glycoverse.github.io/glystats/reference/gly_pca.html)
once and pass the result to
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) or
[`plot_pca()`](https://glycoverse.github.io/glyvis/dev/reference/plot_pca.md).
Both return a `tidyplot` that accepts ggplot2 layers. With a small
number of groups, shapes reinforce the colours. Both score axes use the
same physical distance per unit.

``` r

fit <- gly_pca(x)
scores <- autoplot(
  fit,
  palette = colours,
  label = colnames(x)[1:3],
  width = 65, height = 55
)
scores
```

![Sample scores with three selected IDs and the four groups in the
experiment.](glyvis_files/figure-html/scores-1.png)

A character vector in `label` selects which names to draw. The other
points remain in the panel. Use `label = TRUE` for all names on small
plots. Repulsion may omit crowded text. When several long names compete
for space, glyvis can put numbered labels in the panel and a key in the
caption. Keep that key if you add a caption of your own.

``` r

plot_pca(
  fit, type = "variables", top_n = 5, label = TRUE,
  width = 90, height = 74
)
```

![The five largest loading vectors with the full glycopeptide
identifiers in a key.](glyvis_files/figure-html/loadings-1.png)

Here `top_n` selects the five largest squared loading norms on the
displayed axes. A biplot uses `type = "biplot"` and gives all arrows the
same scale factor, printed below the figure. It leaves the scores and
variance explained unchanged.

## Show the observations and the summary

[`plot_boxplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_boxplot.md)
draws medians and quartiles with 1.5-IQR whiskers. Horizontal jitter
separates observations and is reproducible. `point_position = "beside"`
keeps the median visible. Choose `"overlay"` to place the points over
their boxes.

``` r

plot_boxplot(
  x[1:4, ], palette = colours,
  point_position = "beside", scales = "fixed"
)
```

![The first four glycopeptides on a common abundance scale, in
experiment order.](glyvis_files/figure-html/boxes-1.png)

Fixed axes let readers compare absolute values across panels. The
default `scales = "free_y"` gives each variable its own range. Check the
y-axis labels when comparing figures. The default transformation for a
raw assay is `log2(x + 1e-6)`. Logged assays retain their recorded
scale. See
[`?glyvis_abundance_scale`](https://glycoverse.github.io/glyvis/dev/reference/glyvis_abundance_scale.md)
for the metadata conventions.

## Read the column order from the sample strip

The sample strip uses the same named colours as the scores and boxplots.
Cell colours represent row Z scores. Blue and vermilion represent values
below and above the row mean, respectively.

``` r

plot_heatmap(
  x[1:8, ], show_rownames = TRUE,
  annotation_col = "group", annotation_palette = colours
)
```

![An eight-row clustered heatmap with a four-group sample
strip.](glyvis_files/figure-html/heatmap-1.png)

The strip follows filtering and clustering. Set
`col_cluster_tree = FALSE` to hide the tree but keep its order, or
`cluster_cols = FALSE` to keep the original sample order. Clustering
uses transformed values before optional standardisation. Use
`scale = "none"` to show the abundance values on a sequential scale.

[`plot_corrplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_corrplot.md)
uses a fixed range from -1 to 1 and chooses light or dark text for each
cell. Both matrix functions switch to raster cells above 10,000
displayed cells. Set `raster = FALSE` for vector tiles. Text and tree
lines are separate elements in either case.

## Compare fitted statistics

For a two-group demonstration, take the H and C samples from the second
experiment. The following plots use the fitted statistics supplied by
glystats. A selected example or an in-sample ROC curve does not
establish performance in new samples.

``` r

y <- auto_clean(real_experiment2)
keep <- SummarizedExperiment::colData(y)$group %in% c("H", "C")
two <- y[, keep]
SummarizedExperiment::colData(two)$group <-
  droplevels(SummarizedExperiment::colData(two)$group)
comparison <- gly_limma(two)
results <- comparison$tidy_result
selected <- results$.variable[order(results$p_adj)[1:3]]

plot_volcano(
  comparison, label = selected, log2fc_cutoff = 0.5,
  width = 90, height = 70
)
```

![A volcano plot with selected glycan composition labels and counts in
the legend.](glyvis_files/figure-html/contrasts-1.png)

The counts in the legend describe the plotted observations. The middle
group includes points that miss either threshold. A reported zero
p-value is placed one unit above the largest finite score or cutoff and
explained in the caption. Use `plot_bubble(comparison)` to compare
effect magnitudes by area and signs by colour. Its default selection is
the ten smallest available adjusted p-values.

``` r

roc <- gly_roc(two[1:4, ])
autoplot(roc, type = "dotplot", show_ci = TRUE)
```

![Four ROC AUC estimates and their supplied 95 percent confidence
intervals.](glyvis_files/figure-html/roc-1.png)

`plot_roc(roc)` draws the curves. The dot plot can accommodate a longer
list. Intervals come from the fit. By default they are drawn when each
estimate has at least 3 mm of vertical space. On crowded ranking plots,
tick marks show ranks. Increase `height` to fit the names, or request a
subset with `top_n`.

## Label glycan summaries

Use the raw experiment for pooled abundance weights. The composition
example below counts a fucosylated category from deoxyhexose and a
sialylated category from NeuAc or NeuGc. It cannot resolve the location
of a fucose.

``` r

plot_fuc_sia_pie(real_experiment2, layout = "auto", digits = 1)
```

![Pooled composition counts split into four fucosylation and sialylation
categories.](glyvis_files/figure-html/composition-1.png)

Glycan pies can use radial labels or a key with aligned percentages. The
automatic layout uses a key for small shares, a single category or more
than four categories. Use `layout = "key"` to match a series of panels.
In
[`plot_n_branch_bar()`](https://glycoverse.github.io/glyvis/dev/reference/plot_n_core_pie.md),
a glycan can contribute to several branch motifs. In
[`plot_top10_bar()`](https://glycoverse.github.io/glyvis/dev/reference/plot_top10_bar.md),
the rankings on either side share an axis and are computed
independently.

## Finish and export

Create related ggplot2 panels with
[`theme_glyvis()`](https://glycoverse.github.io/glyvis/dev/reference/theme_glyvis.md)
and
[`glyvis_palette()`](https://glycoverse.github.io/glyvis/dev/reference/theme_glyvis.md).
For a single change to an existing figure, add a ggplot2 component or
use a tidyplots adjustment.

``` r

scores <- scores + ggplot2::theme(legend.position = "bottom")
tidyplots::save_plot(scores, "scores.pdf", view_plot = FALSE)
ggplot2::ggsave(
  "scores.tiff", plot = scores, width = 89, height = 85,
  units = "mm", dpi = 600, bg = "white", compression = "lzw"
)
```

Set the panel `width` and `height` in millimetres when creating a
figure. For boxplots these refer to each facet. The file also needs room
for scales, titles and keys. `save_plot()` can measure a fixed-size plot
automatically. `ggsave()` uses the full page size. Inspect the exported
labels at the intended print size and check the target journal’s
requirements.

## About identifiers

Plots read the identity columns in `identifiers$columns` from glystats
results. New results use `.sample` and `.variable` for axis IDs. Columns
named `sample` and `variable` remain available as metadata, including
for `group_col`. Results saved with the earlier schema remain supported.

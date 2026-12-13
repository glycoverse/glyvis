# Distributions of glycans per site and sites per protein

Draw single-colour bar plots with fixed bins `1`, `2`, `3`, `4`, `5`,
`6`, `7`, and `>=8`, pooling the annotations across all samples.

## Usage

``` r
plot_glycans_per_site(
  x,
  ...,
  weight = "equal",
  label = TRUE,
  glycan_col = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
)

plot_sites_per_protein(
  x,
  ...,
  weight = "equal",
  label = TRUE,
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

  A
  [`glyexp::GlycoproteomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycoproteomicSE.html)
  object.

- ...:

  Must be empty. Supply plotting controls by their full argument names.

- weight:

  Either `"equal"` (default), counting sites or proteins in each bin, or
  `"abundance"`, summing their glycoform abundances over all rows and
  samples with
  [`glydet::wsum()`](https://glycoverse.github.io/glydet/reference/wsum.html).
  Abundance weighting requires non-negative, finite, linear-scale
  abundances; missing values are omitted. These sums describe measured
  glycoforms, not independently measured protein abundance.

- label:

  Show the count or scaled pooled abundance above each bar. Count labels
  are exact. Abundance labels use the same units as the axis.

- glycan_col:

  Row-annotation column identifying glycans. With `NULL` (default),
  complete `glycan_structure` annotations are used. If structures are
  absent or incomplete, a message is printed and `glycan_composition` is
  used for the whole experiment, so structure and composition
  identifiers are never mixed. Supply a column name to select it
  explicitly.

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

A `tidyplot`, also inheriting from `ggplot`. Its `data` contains ordered
`category` bins, `count` (number of sites or proteins), and `value` (the
plotted count or pooled abundance).

## Details

Bars use the first colour in `palette`. The last bin is labelled `8+`.
The default panel width accommodates the category and value labels.

`plot_glycans_per_site()` counts distinct glycans at each combination of
`protein` and `protein_site`. In equal mode, the bar at `2` is the
number of sites carrying exactly two distinct glycans.
`plot_sites_per_protein()` counts distinct `protein_site` positions
within each protein. In equal mode, the bar at `2` is the number of
proteins with exactly two annotated glycosites. Glycan annotations are
not needed for this plot, and neither plot is restricted to N-glycans.

Duplicate measurements do not increase glycan or site counts. Their
abundances are summed in abundance mode. Bin assignments use annotations
regardless of zero or missing assay values; no sample-wise normalization
is performed. All eight bins are retained, including empty bins.

Protein and site identifiers must be complete. For the glycans-per-site
plot, rows missing the selected glycan annotation are excluded with a
warning, including their abundance; sites with no remaining rows are
omitted. Empty input or absence of eligible rows raises an error.

## Examples

``` r
plot_glycans_per_site(glyexp::real_experiment)

plot_sites_per_protein(glyexp::real_experiment)

if (requireNamespace("glydet", quietly = TRUE)) {
  plot_sites_per_protein(glyexp::real_experiment, weight = "abundance")
}
```

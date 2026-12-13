# Top ten glycans by site-specific glycoform count or abundance

Draw mirrored horizontal bars with glycan cartoons at their outer ends.
The left side includes oligomannose; the right side excludes it. Each
side independently selects up to ten glycans, ranked from highest to
lowest from top to bottom, on a shared quantitative scale.

## Usage

``` r
plot_top10_bar(
  x,
  ...,
  weight = "equal",
  label = NULL,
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
  with `glycan_structure`, `protein`, and `protein_site` row annotations
  and `glycan_type = "N"` in metadata.

- ...:

  Must be empty. Supply plotting controls by their full argument names.

- weight:

  Either `"equal"` (default), counting distinct combinations of protein,
  site, and glycan structure, or `"abundance"`, summing linear-scale
  glycoform abundances across all rows and samples. Duplicate
  measurements count once in equal mode and contribute their summed
  abundance otherwise.

- label:

  Show the numerical value between each bar and its glycan. `NULL` shows
  values on panels at least 90 mm wide.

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

A `tidyplot`, also inheriting from `ggplot`. Its `data` contains
`glycan_structure`, `type`, `value`, `side`, and `rank`. Values are
always non-negative; `signed_value` gives their mirrored plotting
coordinates.

## Details

Both sides use a common zero, unit and bar scale. Up to three ranks use
a compact 50 mm square panel. Longer lists use a wider panel with space
for the tallest neighbouring structures. Set dimensions when creating
the plot so that the cartoons can be measured against the available
area.

Classification uses
[`glydet::n_glycan_type()`](https://glycoverse.github.io/glydet/reference/n_glycan_type.html)
with `merge_mannose = TRUE`: oligomannose includes paucimannose and
high-mannose. Missing structures and structures without an N-glycan core
are excluded with a warning; invalid structures or ambiguous
classifications raise an error. Ties are resolved by canonical structure
string. If fewer than ten glycans are available, all are shown; an empty
right side is labelled explicitly.

Equal weighting uses annotations regardless of zero or missing
abundance. Abundance weighting requires non-negative finite values on a
recorded raw scale (missing scale metadata is treated as raw). Missing
values are omitted; all-zero or entirely missing eligible abundance
raises an error. No sample-wise normalization is applied.

## Examples

``` r
if (all(vapply(c("glydet", "glydraw", "glymotif", "glyparse", "glyrepr"),
               requireNamespace, logical(1), quietly = TRUE))) {
  plot_top10_bar(glyexp::real_experiment)
  plot_top10_bar(glyexp::real_experiment, weight = "abundance")
}
```

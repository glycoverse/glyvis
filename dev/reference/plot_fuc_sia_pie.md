# Fucosylation and sialylation distribution

Classify glycans using only their composition and pool all samples.

## Usage

``` r
plot_fuc_sia_pie(
  x,
  ...,
  weight = "equal",
  layout = "auto",
  digits = 1L,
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
  [`glyexp::GlycomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycomicSE.html)
  or
  [`glyexp::GlycoproteomicSE()`](https://glycoverse.github.io/glyexp/reference/GlycoproteomicSE.html)
  with `glycan_composition` row annotations. No structure or glycan-type
  metadata is required.

- ...:

  Must be empty. Supply plotting controls by their full argument names.

- weight:

  Either `"equal"` (default) or `"abundance"`. Equal weighting counts
  distinct compositions, or distinct combinations of `protein`,
  `protein_site`, and composition for glycoproteomics. Abundance
  weighting sums raw, linear-scale abundances across all rows and
  samples, including duplicate measurements. Missing abundances are
  omitted; negative and infinite values and recorded non-raw scales are
  rejected.

- layout:

  Pie labels can surround the sectors (`"radial"`) or form an aligned
  key (`"key"`). `"auto"` uses the key for more than four categories, a
  single category, or any share below 4%. Automatic dimensions account
  for the size of both text and cartoons.

- digits:

  Number of decimal places in pie percentages (0 to 6). Small positive
  shares are distinguished from zero.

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

A `tidyplot`, also inheriting from `ggplot`, with `category`, `value`,
and `proportion` in its `data`. All four categories are retained,
including zero-valued categories. Proportions use the total eligible
count or abundance as the denominator.

## Details

Categories are ordered as `Fuc+, Sia+`, `Fuc+, Sia-`, `Fuc-, Sia+`, and
`Fuc-, Sia-`. Fucose is inferred from `dHex` (including concrete Fuc);
sialic acid includes both `NeuAc` and `NeuGc`. Counts greater than zero
indicate presence. This does not distinguish core from antennal fucose.
Each sector is annotated with its Fuc/Sia category and percentage.
Missing compositions are excluded with a warning. Invalid compositions
raise an error. Equal weighting counts annotations regardless of assay
missingness. No sample-wise normalization is applied. Empty eligible
input and non-positive total abundance raise an error.

## Examples

``` r
if (requireNamespace("glyrepr", quietly = TRUE)) {
  plot_fuc_sia_pie(glyexp::real_experiment2)
}
```

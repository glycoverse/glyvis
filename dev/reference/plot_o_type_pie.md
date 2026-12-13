# O-GalNAc core distribution

Summarize O-GalNAc cores across all samples, with glycan cartoons.

## Usage

``` r
plot_o_type_pie(
  x,
  ...,
  weight = "equal",
  layout = "auto",
  digits = 1L,
  core_set = "4cores",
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
  with `glycan_structure` row annotations and `glycan_type = "O"`
  metadata.

- ...:

  Must be empty. Supply plotting controls by their full argument names.

- weight:

  Either `"equal"` (default) or `"abundance"`. Equal weighting counts
  distinct glycan structures in glycomics, or distinct combinations of
  `protein`, `protein_site`, and glycan structure in glycoproteomics.
  Abundance weighting uses
  [`glydet::wsum()`](https://glycoverse.github.io/glydet/reference/wsum.html)
  to sum the original linear-scale abundances over all rows and samples.
  Duplicate measurements contribute their summed abundance. Missing
  abundances are omitted; negative or infinite values and recorded
  non-raw scales are rejected.

- layout:

  Pie labels can surround the sectors (`"radial"`) or form an aligned
  key (`"key"`). `"auto"` uses the key for more than four categories, a
  single category, or any share below 4%. Automatic dimensions account
  for the size of both text and cartoons.

- digits:

  Number of decimal places in pie percentages (0 to 6). Small positive
  shares are distinguished from zero.

- core_set:

  Either `"4cores"` (default), showing Core 1-4, or `"8cores"`, showing
  Core 1-8.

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
`category`, `value`, `proportion`, and `glycan_structure`. Proportions
use only glycoforms matching the selected cores as the denominator. All
selected cores retain their cartoon labels, including zero-valued
categories.

## Details

Cores are matched at the reducing end using monosaccharide identities
and linkages. Core 2 takes precedence over Core 1, and Core 4 over Core
3; both branched cores take precedence over Core 6. Extended cores are
included. Missing structures and structures not matching the selected
core set are excluded with a warning. Invalid structure strings raise an
error. Reducing-end alditol status is ignored for classification but
retained for distinct glycoform counting. Weighting follows
[`plot_n_type_pie()`](https://glycoverse.github.io/glyvis/dev/reference/plot_n_core_pie.md).

## Examples

``` r
if (all(vapply(c("glydet", "glydraw", "glymotif", "glyparse", "glyrepr"),
               requireNamespace, logical(1), quietly = TRUE))) {
  structures <- glyrepr::o_glycan_core_1()
  x <- glyexp::GlycomicSE(
    matrix(1, 1, 1),
    rowData = S4Vectors::DataFrame(
      glycan_structure = structures,
      glycan_composition = glyrepr::as_glycan_composition(structures)
    ),
    metadata = list(glycan_type = "O")
  )
  plot_o_type_pie(x)
  plot_o_type_pie(x, core_set = "8cores")
}
```

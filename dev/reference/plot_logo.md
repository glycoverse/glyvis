# Logo Plot

Draw a sequence logo from distinct site sequences. Position zero is the
glycosite. Letter heights use information content (bits) by default.
Positions with insufficient flanking amino acids will be padded with
"X".

## Usage

``` r
plot_logo(
  x,
  ...,
  n_aa = 5L,
  fasta = NULL,
  tax_id = 9606L,
  logo_args = list(),
  show_legend = TRUE,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
)

# S3 method for class 'GlycoproteomicSE'
plot_logo(
  x,
  ...,
  n_aa = 5L,
  fasta = NULL,
  tax_id = 9606L,
  logo_args = list(),
  show_legend = TRUE,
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

- n_aa:

  The number of amino acids to the left and right of the glycosylation
  site. For example, if `n_aa = 5`, the resulting sequence will contain
  11 amino acids.

- fasta:

  The path to the FASTA file containing protein sequences. If
  [`glyclean::add_site_seq()`](https://glycoverse.github.io/glyclean/reference/add_site_seq.html)
  has been called on the experiment, this argument can be omitted. When
  `site_sequence` is missing and `fasta` is `NULL`, UniProt.ws is used
  to fetch protein sequences automatically.

- tax_id:

  The NCBI taxonomy ID used for UniProt.ws lookups. Defaults to 9606.

- logo_args:

  Named list of glyph options passed to
  [`ggseqlogo::geom_logo()`](https://rdrr.io/pkg/ggseqlogo/man/geom_logo.html),
  for example `list(method = "prob")`. An explicit
  `logo_args$col_scheme` takes precedence over `palette`.

- show_legend:

  Show the residue colour key. By default, ggseqlogo's amino acid groups
  (Acidic, Basic, Hydrophobic, Neutral and Polar) use stable colours
  across panels.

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

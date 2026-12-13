# Changelog

## glyvis (development version)

## glyvis 0.11.0

### Plot styling and layout

- All `plot_*()` and
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  methods use a shared theme, stable group colours and plot sizes that
  adapt to the data. Use
  [`theme_glyvis()`](https://glycoverse.github.io/glyvis/dev/reference/theme_glyvis.md)
  and
  [`glyvis_palette()`](https://glycoverse.github.io/glyvis/dev/reference/theme_glyvis.md)
  to match companion ggplot2 panels. (#40)
- [`plot_boxplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_boxplot.md)
  places observations beside the boxes with reproducible jitter. Use
  `point_position = "overlay"` to draw them over the boxes. (#40)
- Ranked plots use rank ticks when names would overlap. Plots show zero
  p-values at a defined position. (#40)

### Plot options and annotations

- Glycan pies use `layout` and `digits` to position annotations and
  format percentages. Glycan bar plots support direct value labels with
  `label`. (#40)
- [`plot_bubble()`](https://glycoverse.github.io/glyvis/dev/reference/plot_bubble.md)
  separates effect direction from magnitude and adds `alpha` and
  `max_size`. (#40)
- [`plot_heatmap()`](https://glycoverse.github.io/glyvis/dev/reference/plot_heatmap.md)
  can display a sample annotation strip with `annotation_col` and
  `annotation_palette`. It shares raster and missing-value controls with
  [`plot_corrplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_corrplot.md),
  which also supports `show_names` and contrasting cell labels. (#40)
- [`plot_logo()`](https://glycoverse.github.io/glyvis/dev/reference/plot_logo.md)
  uses a residue colour key that can be hidden with
  `show_legend = FALSE`. (#40)
- [`plot_pca()`](https://glycoverse.github.io/glyvis/dev/reference/plot_pca.md),
  [`plot_plsda()`](https://glycoverse.github.io/glyvis/dev/reference/plot_plsda.md),
  [`plot_oplsda()`](https://glycoverse.github.io/glyvis/dev/reference/plot_oplsda.md),
  [`plot_umap()`](https://glycoverse.github.io/glyvis/dev/reference/plot_umap.md),
  [`plot_tsne()`](https://glycoverse.github.io/glyvis/dev/reference/plot_tsne.md)
  and
  [`plot_volcano()`](https://glycoverse.github.io/glyvis/dev/reference/plot_volcano.md)
  accept selected IDs in `label`. Long labels can use a numbered key.
  PCA, t-SNE and UMAP preserve equal distances along both axes. (#40)
- [`plot_roc()`](https://glycoverse.github.io/glyvis/dev/reference/plot_roc.md)
  adds AUC values to curve legends and can show supplied 95% confidence
  intervals on dot plots. Use `show_auc` and `show_ci` to control them.
  (#40)
- [`plot_top10_bar()`](https://glycoverse.github.io/glyvis/dev/reference/plot_top10_bar.md)
  aligns both rankings on a shared scale. (#40)
- [`plot_volcano()`](https://glycoverse.github.io/glyvis/dev/reference/plot_volcano.md)
  counts points by threshold status. (#40)

## glyvis 0.10.0

### Breaking changes

- Plotting functions and `fortify()` no longer accept
  `glyexp::experiment()` objects. Use a `SummarizedExperiment` for
  abundance plots and the corresponding `GlycomicSE` or
  `GlycoproteomicSE` class for glycan-specific plots. Read axis IDs from
  `.sample` and `.variable` in fortified data. (#38)

### New features

- New
  [`plot_bubble()`](https://glycoverse.github.io/glyvis/dev/reference/plot_bubble.md)
  displays test significance and effect magnitudes from fitted glystats
  results. The ten smallest plotted p-values are shown by default. Use
  `variables` to select fitted IDs without the default limit. Set-test
  results also support this plot through
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html).
  (#11)

## glyvis 0.9.0

### Breaking changes

- Plotting options in `plot_*()` and
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  must now be supplied by their full names. Positional options, partial
  names, and unused arguments in `...` raise an error. Change calls such
  as `plot_pca(x, "biplot")` to `plot_pca(x, type = "biplot")`. (#32)

### New features

- `plot_*()` functions and their
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  methods list supported plotting and styling options, with their full
  argument names and defaults, in each help page. (#32)
- [`plot_boxplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_boxplot.md)
  gains a `variables` argument to select rows of a
  `SummarizedExperiment` by name before applying the 25-variable limit.
  (#25)
- New
  [`plot_fuc_sia_pie()`](https://glycoverse.github.io/glyvis/dev/reference/plot_fuc_sia_pie.md)
  groups compositions by fucosylation and sialylation, including both
  NeuAc and NeuGc. Slices can show counts or pooled abundance. (#28)
- New
  [`plot_glycans_per_site()`](https://glycoverse.github.io/glyvis/dev/reference/plot_glycans_per_site.md)
  and
  [`plot_sites_per_protein()`](https://glycoverse.github.io/glyvis/dev/reference/plot_glycans_per_site.md)
  summarize glycoproteomic diversity in bins from 1 through 7 and 8 or
  more, with optional pooled abundance weighting. Glycan counts use
  structures when available and fall back to compositions when
  structural annotations are incomplete. (#26)
- [`plot_heatmap()`](https://glycoverse.github.io/glyvis/dev/reference/plot_heatmap.md)
  and container
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  methods now display clustering trees by default. Set
  `row_cluster_tree = FALSE` or `col_cluster_tree = FALSE` to hide
  either tree while preserving the clustered order. (#33)
- New
  [`plot_isomers_per_comp()`](https://glycoverse.github.io/glyvis/dev/reference/plot_isomers_per_comp.md)
  counts distinct annotated structures per composition across samples,
  proteins, and sites, with optional pooled abundance weighting. (#31)
- New
  [`plot_n_branch_pie()`](https://glycoverse.github.io/glyvis/dev/reference/plot_n_core_pie.md)
  groups N-glycans by antenna count and illustrates the zero- to
  four-antenna categories with glycan cartoons. Slices can show counts
  or pooled abundance. (#29)
- New
  [`plot_n_core_pie()`](https://glycoverse.github.io/glyvis/dev/reference/plot_n_core_pie.md),
  [`plot_n_type_pie()`](https://glycoverse.github.io/glyvis/dev/reference/plot_n_core_pie.md),
  and
  [`plot_n_branch_bar()`](https://glycoverse.github.io/glyvis/dev/reference/plot_n_core_pie.md)
  show N-glycan core, type, and branch distributions with glycan
  cartoons. Choose counts of distinct glycans or site-specific
  glycoforms, or weight by pooled abundance. (#26)
- New
  [`plot_o_type_pie()`](https://glycoverse.github.io/glyvis/dev/reference/plot_o_type_pie.md)
  shows O-GalNAc core distributions with glycan cartoons. Choose Core
  1–4 or Core 1–8 and weight slices by counts or pooled abundance. (#27)
- New
  [`plot_top10_bar()`](https://glycoverse.github.io/glyvis/dev/reference/plot_top10_bar.md)
  compares the ten highest-ranked N-glycans with and without
  oligomannose in a mirrored bar chart. Each side ranks glycans
  independently by site-specific glycoform count or pooled abundance.
  (#30)

### Minor improvements and fixes

- Plots use the tidyplots default palettes. Heatmaps and correlation
  plots use a blue–white–red scale, and volcano plots show unchanged
  points in grey. (#34)
- [`plot_logo()`](https://glycoverse.github.io/glyvis/dev/reference/plot_logo.md)
  reports the original UniProt lookup error and suggests retrying or
  supplying a local FASTA file. (#24)

## glyvis 0.8.0

### Breaking changes

- `plot_*()` and
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  now return composable `tidyplot` objects; arguments specific to the
  former plotting backends error, so use the common options in
  [`?glyvis_plot_options`](https://glycoverse.github.io/glyvis/dev/reference/glyvis_plot_options.md)
  or tidyplots adjustment functions instead, and pass logo geometry
  options in `logo_args`. (#8)
- [`plot_heatmap()`](https://glycoverse.github.io/glyvis/dev/reference/plot_heatmap.md)
  retains clustering order but no longer embeds dendrograms; use the
  hierarchical-clustering
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  method to display a tree. (#8)

### New features

- Boxplots, heatmaps, and their container
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  methods accept `log_transform = NULL`. Raw or legacy inputs use
  `log2(x + 1e-6)` instead of `log2(x + 1)` by default; recorded `log`,
  `log2`, `log10`, and `logx` values are not logged twice. `FALSE`
  preserves input values, while `TRUE` warns and is ignored for already
  logged inputs. Labels now reflect the selected scale.
- `plot_*()` and
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  use tidyplots with its default 50 by 50 mm plot areas, consistent
  typography, palettes, white backgrounds, and common styling options;
  named palettes preserve group colors across subsets. (#8)
- [`plot_boxplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_boxplot.md)
  shows individual observations, removes redundant legends, wraps long
  facet labels, and accepts facet layout options. (#8)
- [`plot_heatmap()`](https://glycoverse.github.io/glyvis/dev/reference/plot_heatmap.md)
  uses symmetric color limits for standardized values, preserves missing
  cells, and hides column labels automatically above 40 samples. (#8)
- [`plot_pca()`](https://glycoverse.github.io/glyvis/dev/reference/plot_pca.md)
  and other score plots emphasize observations with optional labels and
  ellipses; loading and ranked plots retain all variables unless `top_n`
  is explicitly supplied. (#8)

### Minor improvements and bug fixes

- SE fortification uses `.sample` and `.variable` axis IDs and preserves
  ordinary annotations. Direct boxplots select grouping values from
  `colData`, including `sample` or columns that collide with plotting
  fields; legacy experiment output is unchanged. (#23)
- Statistical plots support glystats results with `.variable` and
  `.sample` identity columns, retaining ordinary `variable`/`sample`
  annotations and compatibility with saved legacy results. (#22)
- Fortifying experiment containers joins annotations by position,
  avoiding row multiplication and metadata misalignment when sample or
  feature names are duplicated.
- Volcano plots now fail clearly when the selected comparison has no
  available `log2fc` values, including `logx` results and raw-scale
  limma analyses, instead of returning an empty plot. Partially missing
  fold changes remain supported.
- Container-based limma volcano plots now require a contrast when
  multiple comparisons are present and honor an explicit `contrast`,
  matching the result-based plotting method.
- [`plot_boxplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_boxplot.md)
  now plots log2-transformed abundance values with a matching axis
  label. (#7)
- [`plot_corrplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_corrplot.md)
  and correlation
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  methods now display the supplied correlation coefficients without
  recomputing correlations;
  [`plot_corrplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_corrplot.md)
  forwards plotting options. (#7)
- [`plot_heatmap()`](https://glycoverse.github.io/glyvis/dev/reference/plot_heatmap.md)
  now allows supplied options to override defaults, including row
  labels, scaling, clustering, and missing-value colors. (#7)
- [`plot_pca()`](https://glycoverse.github.io/glyvis/dev/reference/plot_pca.md)
  now forwards explicit groups, group columns, and plotting options
  consistently across supported inputs. (#7)

## glyvis 0.7.2

- Documentation now recommends `GlycomicSE` and `GlycoproteomicSE`
  containers for Stage II of glycoverse/glyexp#15. (#6)

## glyvis 0.7.1

- [`plot_logo()`](https://glycoverse.github.io/glyvis/dev/reference/plot_logo.md)
  now recognizes glycoproteomics experiments consistently across legacy
  and current `glyexp` containers.

## glyvis 0.7.0

### New features

- Experiment visualization methods now accept `SummarizedExperiment`
  inputs, including `GlycomicSE` and `GlycoproteomicSE`;
  [`plot_logo()`](https://glycoverse.github.io/glyvis/dev/reference/plot_logo.md)
  remains limited to glycoproteomics data. (#5)

### Breaking changes

- Remove enrichment plotting functions and methods because the
  corresponding `glystats::gly_enrich_*()` functions have been removed.
  (#4)

### Minor improvements and bug fixes

- [`plot_corrplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_corrplot.md)
  now preserves feature labels that are not syntactic R identifiers.

## glyvis 0.6.0

### Breaking changes

- Remove stale
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  methods for `glystats_cc_res` and `glystats_wgcna_res` objects because
  the corresponding `glystats` functions have been removed.

## glyvis 0.5.1

### Minor improvements and bug fixes

- Update dependency strategy to use the r-universe repo.

## glyvis 0.5.0

### New features

- [`plot_logo()`](https://glycoverse.github.io/glyvis/dev/reference/plot_logo.md)
  now fetches protein sequences from Uniprot automatically if a fasta
  file is not provided.

## glyvis 0.4.5

### Minor improvements and bug fixes

- Fix the bug that
  [`plot_heatmap()`](https://glycoverse.github.io/glyvis/dev/reference/plot_heatmap.md)
  cannot handle NA values. Now a more robust clustering method is used
  and zero-variance variables are removed.

## glyvis 0.4.4

### Minor improvements and bug fixes

- Suppress harmless warnings in
  [`plot_volcano()`](https://glycoverse.github.io/glyvis/dev/reference/plot_volcano.md)
  and
  [`plot_pca()`](https://glycoverse.github.io/glyvis/dev/reference/plot_pca.md).

## glyvis 0.4.3

### Minor improvements and bug fixes

- Fix the bug that
  [`plot_heatmap()`](https://glycoverse.github.io/glyvis/dev/reference/plot_heatmap.md)
  always sends the plot to the plot panel even when the result is passed
  to a variable.

## glyvis 0.4.2

### Minor improvements and bug fixes

- Fix the bug that
  [`plot_volcano()`](https://glycoverse.github.io/glyvis/dev/reference/plot_volcano.md)
  cannot correctly handle the `contrast` argument for
  [`glystats::gly_limma()`](https://glycoverse.github.io/glystats/reference/gly_limma.html)
  results.
- Fix the bug that
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  method for
  [`glystats::gly_limma()`](https://glycoverse.github.io/glystats/reference/gly_limma.html)
  results does not work.

## glyvis 0.4.1

### Minor improvements and bug fixes

- [`plot_volcano()`](https://glycoverse.github.io/glyvis/dev/reference/plot_volcano.md)
  now supports
  [`glystats::gly_limma()`](https://glycoverse.github.io/glystats/reference/gly_limma.html)
  results with multiple contrasts.
- Use `pheatmap` and `ggplotify` in
  [`plot_heatmap()`](https://glycoverse.github.io/glyvis/dev/reference/plot_heatmap.md)
  to plot heatmaps.
- Remove
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  for `glystats_wgcna_res` objects for now. It will be re-implemented in
  the future with more features.

## glyvis 0.4.0

We redesign most `plot_xxx()` functions to make them more flexible.
Previously, these functions only accepts a `glyexp::experiment()`
object. Now, they also accept corresponding `glystats` results, to be
more intuitive and convenient.

We also redesign the argument passing strategies in `plot_xxx()`
functions, making clear separation between underlying statistical
functions and plotting functions.

### New features

- Add
  [`plot_oplsda()`](https://glycoverse.github.io/glyvis/dev/reference/plot_oplsda.md)
  to plot OPLS-DA plot from `glyexp::experiment()` or
  [`glystats::gly_oplsda()`](https://glycoverse.github.io/glystats/reference/gly_oplsda.html)
  results.
- Add
  [`plot_plsda()`](https://glycoverse.github.io/glyvis/dev/reference/plot_plsda.md)
  to plot PLS-DA plot from `glyexp::experiment()` or
  [`glystats::gly_plsda()`](https://glycoverse.github.io/glystats/reference/gly_plsda.html)
  results.
- Add `plot_enrich()` to plot dotplot, barplot, or network plot from
  `glyexp::experiment()` or `glystats` enrichment functions
  (`glystats::gly_enrich_go()`, `glystats::gly_enrich_kegg()`,
  `glystats::gly_enrich_reactome()`).
- [`plot_corrplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_corrplot.md)
  now supports
  [`glystats::gly_cor()`](https://glycoverse.github.io/glystats/reference/gly_cor.html)
  results.
- [`plot_pca()`](https://glycoverse.github.io/glyvis/dev/reference/plot_pca.md)
  now supports
  [`glystats::gly_pca()`](https://glycoverse.github.io/glystats/reference/gly_pca.html)
  results.
- [`plot_roc()`](https://glycoverse.github.io/glyvis/dev/reference/plot_roc.md)
  now supports
  [`glystats::gly_roc()`](https://glycoverse.github.io/glystats/reference/gly_roc.html)
  results.
- [`plot_tsne()`](https://glycoverse.github.io/glyvis/dev/reference/plot_tsne.md)
  now supports
  [`glystats::gly_tsne()`](https://glycoverse.github.io/glystats/reference/gly_tsne.html)
  results.
- [`plot_umap()`](https://glycoverse.github.io/glyvis/dev/reference/plot_umap.md)
  now supports
  [`glystats::gly_umap()`](https://glycoverse.github.io/glystats/reference/gly_umap.html)
  results.
- [`plot_volcano()`](https://glycoverse.github.io/glyvis/dev/reference/plot_volcano.md)
  now supports
  [`glystats::gly_ttest()`](https://glycoverse.github.io/glystats/reference/gly_ttest.html),
  [`glystats::gly_wilcox()`](https://glycoverse.github.io/glystats/reference/gly_wilcox.html),
  or
  [`glystats::gly_limma()`](https://glycoverse.github.io/glystats/reference/gly_limma.html)
  results.
- Add a `stats_args` parameter to
  [`plot_corrplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_corrplot.md),
  [`plot_pca()`](https://glycoverse.github.io/glyvis/dev/reference/plot_pca.md),
  [`plot_roc()`](https://glycoverse.github.io/glyvis/dev/reference/plot_roc.md),
  [`plot_tsne()`](https://glycoverse.github.io/glyvis/dev/reference/plot_tsne.md),
  [`plot_umap()`](https://glycoverse.github.io/glyvis/dev/reference/plot_umap.md),
  and
  [`plot_volcano()`](https://glycoverse.github.io/glyvis/dev/reference/plot_volcano.md),
  to support specifying arguments for underlying glystats functions.
- `...` in all `plot_xxx()` functions is passed to underlying plotting
  functions (if any).

### Minor improvements and bug fixes

- Add descriptions about supported data types in the documentation of
  all `plot_xxx()` functions.
- Fix some inconsistent argument passiing in `plot_xxx()` functions.

## glyvis 0.3.1

### Minor improvements and bug fixes

- Fix bugs introduced by the breaking changes in `glyexp` 0.10.0.

## glyvis 0.3.0

### New features

- Add a `test` parameter to
  [`plot_volcano()`](https://glycoverse.github.io/glyvis/dev/reference/plot_volcano.md)
  to specify the statistical test type.
- Add
  [`plot_boxplot()`](https://glycoverse.github.io/glyvis/dev/reference/plot_boxplot.md)
  to plot grouped boxplots for experiment objects.
- ROC curves can be plotted for
  [`glystats::gly_roc()`](https://glycoverse.github.io/glystats/reference/gly_roc.html)
  results using
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  now.
- Add
  [`plot_roc()`](https://glycoverse.github.io/glyvis/dev/reference/plot_roc.md)
  to plot ROC curves directly from experiment objects.

### Minor improvements and bug fixes

- Better volcano plots using `EnhancedVolcano` package.
- Fix the inconsistent behaviour of plotting experiment objects with
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html).
  Previously, boxplots were actually plotted when `type = "barplot"`.
  Now boxplots grouped by the group column are plotted, faceted by
  variables, when `type = "boxplot"`.
- Use
  [`rlang::check_installed()`](https://rlang.r-lib.org/reference/is_installed.html)
  for better optional dependency checking.

## glyvis 0.2.1

### Minor improvements and bug fixes

- Adapt to the breaking changes in `glystats` v0.5.0.

## glyvis 0.2.0

### New features

- Add
  [`plot_logo()`](https://glycoverse.github.io/glyvis/dev/reference/plot_logo.md)
  to plot logo plots for glycosites.

### Minor improvements and bug fixes

- Re-export
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  from `ggplot2` to prevent the ‘could not find function “autoplot”’
  error when `ggplot2` is not loaded.
- Add a Get Started vignette.

## glyvis 0.1.2

### Minor improvements and bug fixes

- Update dependencies to depend on release versions of glycoverse
  packages.

## glyvis 0.1.1

### Minor improvements and bug fixes

- Fix bugs in tests introduced by `glyexp` v0.8.0.

## glyvis 0.1.0

- First release.

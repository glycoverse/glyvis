#' Customize and export glyvis plots
#'
#' All `plot_*()` functions and statistical `autoplot()` methods return a
#' `tidyplot`, which also inherits from `ggplot`. Continue styling with
#' `tidyplots::adjust_*()` functions, add components with `tidyplots::add_*()`,
#' or use ordinary ggplot2 layers. No global theme or options are changed.
#'
#' All plotting controls follow `...` in public function signatures. Supply
#' their full argument names. Only the input object is positional.
#'
#' @param ... Must be empty. Supply plotting controls by their full argument names.
#' @param title Optional plot title. Long strings wrap to fit the plot width.
#' @param width,height Plot-area dimensions in millimetres, per panel for
#'   faceted boxplots. `NULL` selects a size for the plot type and data density.
#'   Use `NA` to fit the available device. Allow extra page space for axes,
#'   captions and legends.
#' @param fontsize Base text size in points. Defaults to 9.
#' @param family Font family. Defaults to `"sans"`.
#' @param palette A named colour vector maps groups to fixed colours across
#'   plots and subsets. Unnamed palettes follow factor order. `NULL`
#'   uses [glyvis_palette()]. Groups with the same factor levels keep their
#'   colours even when a level is absent. Blue and vermilion encode negative
#'   and positive effects. Standardized heatmaps and correlations use a
#'   zero-centred diverging scale. Unstandardized heatmaps use a sequential
#'   scale. Single-series plots use the first colour.
#'
#' @details
#' All plots use [theme_glyvis()]. Add `ggplot2::theme()` to change an
#' individual property, such as the legend position. Use `theme_glyvis()`
#' and `glyvis_palette()` in related ggplot2 panels.
#'
#' Plot-specific controls are explicit named arguments of the corresponding
#' plotting functions and their `autoplot()` methods. See [plot_pca()],
#' [plot_plsda()], [plot_oplsda()], [plot_tsne()], [plot_umap()],
#' [plot_volcano()], [plot_roc()], [plot_boxplot()], [plot_heatmap()],
#' [plot_corrplot()], [plot_bubble()], and [plot_logo()] for defaults and details.
#' Glycan summaries document their controls in [plot_n_core_pie()],
#' [plot_n_type_pie()], [plot_n_branch_pie()], [plot_n_branch_bar()],
#' [plot_fuc_sia_pie()], [plot_o_type_pie()], [plot_isomers_per_comp()],
#' [plot_glycans_per_site()], [plot_sites_per_protein()], and [plot_top10_bar()].
#'
#' @section Migration from earlier backends:
#' Arguments specific to factoextra, EnhancedVolcano, GGally, pheatmap, and
#' ggdendrogram are no longer forwarded. Unsupported arguments error instead
#' of being ignored. Use the documented arguments or modify the returned tidyplot.
#' Replace PCA `geom = "point"` with the default `label = FALSE`,
#' `repel = TRUE` with `label = TRUE`, and volcano `pointSize` with `point_size`.
#' Move ggseqlogo arguments from `...` into `logo_args`.
#'
#' @section Labelling dense plots:
#' Use `label = c("S1", "S4")` on sample plots to identify just two samples.
#' Other points remain visible. Loading and volcano labels take variable IDs.
#' For 2 to 12 labels, long names may use a numbered key in the caption.
#' Preserve this key when editing the caption. Repulsion can omit crowded
#' text. On dense ranked plots, rank ticks take the place of overlapping IDs.
#' Use `top_n` to select a shorter list or increase `height` to give labels room.
#'
#' @section Export:
#' Set panel dimensions when creating the plot so that equal-unit axes,
#' label spacing and cartoon sizes can use the final aspect ratio.
#' [tidyplots::save_plot()] can size the file around a fixed panel.
#' With [ggplot2::ggsave()], supply the whole page width, height and units.
#' PDF and SVG can preserve editable text. Large heatmaps and correlations
#' use raster cells by default above 10,000 cells. Use `raster = FALSE` to
#' retain vector tiles. Inspect fonts and labels at the final physical size.
#'
#' @examples
#' if (requireNamespace("glystats", quietly = TRUE)) {
#'   mat <- matrix(c(3, 8, 5, 9, 2, 7, 6, 4, 1, 5, 6, 2), nrow = 3,
#'     dimnames = list(paste0("V", 1:3), paste0("S", 1:4)))
#'   se <- SummarizedExperiment::SummarizedExperiment(assays = list(mat))
#'   p <- plot_pca(se, label = c("S1", "S4"), width = 65, height = 55)
#'   p + ggplot2::labs(title = "Sample scores")
#' }
#' @name glyvis_plot_options
NULL

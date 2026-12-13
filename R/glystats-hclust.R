#' Plots for Hierarchical Clustering
#'
#' Draw a dendrogram on a tidyplots canvas.
#'
#' @param object A `glystats_hclust_res` object.
#' @param rotate Display the dendrogram horizontally.
#' @param labels Display leaf labels. The plot grows along the leaf axis
#'   up to 150 mm by default. Labels that still overlap are omitted. Increase
#'   `width` (or `height` for a horizontal tree) to fit more names.
#' @inheritParams glyvis_plot_options
#' @returns A `tidyplot` object, also inheriting from `ggplot`.
#' @export
autoplot.glystats_hclust_res <- function(
  object,
  ...,
  rotate = FALSE,
  labels = TRUE,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  rlang::check_installed("ggdendro")
  checkmate::assert_flag(rotate)
  checkmate::assert_flag(labels)
  dendro <- ggdendro::dendro_data(object$raw_result)
  checkmate::assert_number(fontsize, lower = 1, finite = TRUE)
  leaves <- dendro$labels
  n <- nrow(leaves)
  text_mm <- fontsize * 0.88 / .pt
  label_width <- (max(nchar(as.character(leaves$label))) * 0.57 + 0.65) *
    text_mm
  step <- if (!rotate && label_width <= 7) label_width else 1.4 * text_mm
  span <- if (labels) min(150, max(50, n * step)) else 50
  if (is.null(width)) {
    width <- if (rotate) 42 else span
  }
  if (is.null(height)) {
    height <- if (rotate) span else 42
  }
  p <- .glyvis_plot(
    dendro$segments,
    "x",
    "y",
    ...,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette
  ) +
    geom_segment(
      aes(xend = .data$xend, yend = .data$yend),
      colour = if (is.null(palette)) .glyvis_muted else unname(palette[1]),
      linewidth = if (n > 80) 0.2 else 0.32,
      lineend = "square"
    ) +
    labs(x = NULL, y = "Height")
  # Suppress the replacement messages for the two default tidyplot scales.
  leaf_scale <- if (rotate) scale_x_reverse else scale_x_continuous
  p <- suppressMessages(
    p +
      leaf_scale(
        breaks = if (labels) leaves$x else NULL,
        labels = if (labels) leaves$label else NULL,
        expand = expansion(add = 0.55),
        guide = guide_axis(check.overlap = TRUE)
      ) +
      scale_y_continuous(
        limits = c(0, NA),
        expand = expansion(mult = c(0, 0.04))
      )
  )
  if (rotate) {
    return(
      p +
        coord_flip() +
        theme(axis.line.y = element_blank(), axis.ticks.y = element_blank())
    )
  }
  space <- if (is.na(width)) span else width
  turn <- labels && n * label_width > space
  p +
    theme(
      axis.line.x = element_blank(),
      axis.ticks.x = element_blank(),
      axis.text.x = element_text(
        angle = if (turn) 90 else 0,
        hjust = if (turn) 1 else 0.5,
        vjust = if (turn) 0.5 else 1
      )
    )
}

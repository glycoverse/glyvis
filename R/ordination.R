# Fixed tidyplots panels override ggplot2's normal aspect-ratio sizing.
# Expand the shorter data range after all layers (including ellipses and
# biplot arrows) train the scales. This preserves distances and arrow angles.
.glyvis_equal <- function(p) {
  ratio <- p$tidyplot$height / p$tidyplot$width
  if (!is.finite(ratio)) {
    return(coord_fixed())
  }
  ggproto(
    NULL,
    coord_fixed(),
    panel_ratio = ratio,
    setup_panel_params = function(self, scale_x, scale_y, params) {
      base <- ggproto_parent(CoordCartesian, self)
      scales <- base$setup_panel_params(scale_x, scale_y, params)
      span <- max(diff(scales$x.range), diff(scales$y.range) / self$panel_ratio)
      limits <- list(
        x = mean(scales$x.range) + c(-0.5, 0.5) * span,
        y = mean(scales$y.range) + c(-0.5, 0.5) * span * self$panel_ratio
      )
      fixed <- ggproto(NULL, self, limits = limits)
      params$expand[] <- FALSE
      ggproto_parent(CoordCartesian, fixed)$setup_panel_params(
        scale_x,
        scale_y,
        params
      )
    }
  )
}

.glyvis_scatter <- function(
  df,
  x,
  y,
  group = NULL,
  label_col = NULL,
  label = FALSE,
  add_ellipse = FALSE,
  point_size = 2,
  alpha = 0.8,
  shapes = TRUE,
  width = NULL,
  height = NULL,
  ...
) {
  checkmate::assert_flag(add_ellipse)
  checkmate::assert_number(point_size, lower = 0, finite = TRUE)
  checkmate::assert_number(alpha, lower = 0, upper = 1)
  if (!is.null(group) && !group %in% names(df)) {
    group <- NULL
  }
  if (is.null(group) && add_ellipse) {
    cli::cli_abort("Can't add ellipse to scatter plot without group.")
  }
  # Give crowded sample clouds extra space without thinning points.
  if (shapes && nrow(df) > 80L) {
    if (is.null(width)) {
      width <- 65
    }
    if (is.null(height)) height <- 65
  }
  p <- .glyvis_plot(df, x, y, group, width = width, height = height, ...)
  values <- if (!is.null(group)) df[[group]]
  symbols <- c(21, 24, 22, 23, 25)
  if (
    shapes &&
      !is.null(values) &&
      !is.numeric(values) &&
      (nlevels(as.factor(values)) <= length(symbols) || anyNA(values))
  ) {
    ids <- levels(as.factor(values))
    if (length(ids) > length(symbols)) {
      symbols <- rep(21, length(ids))
    }
    p <- p +
      geom_point(
        aes(
          shape = .data[[group]],
          colour = stage(
            .data[[group]],
            after_scale = ifelse(
              .data$shape == 4,
              .glyvis_muted,
              scales::col_mix(.data$colour, "white", 0.8)
            )
          )
        ),
        size = point_size,
        alpha = alpha,
        stroke = 0.3
      ) +
      scale_shape_manual(
        name = NULL,
        values = stats::setNames(symbols[seq_along(ids)], ids),
        na.value = 4,
        labels = p$scales$get_scales("colour")$labels
      )
  } else {
    p <- p +
      geom_point(shape = 21, size = point_size, alpha = alpha, stroke = 0.3)
  }
  if (add_ellipse) {
    p <- p + stat_ellipse(linewidth = 0.38, alpha = 0.8, show.legend = FALSE)
  }
  padding <- if (identical(label, FALSE)) 0.08 else 0.15
  for (axis in c("x", "y")) {
    scale <- p$scales$get_scales(axis)
    scale$expand <- expansion(mult = padding)
  }
  .glyvis_labels(p, .glyvis_label_data(df, x, y, label_col), label)
}

.glyvis_arrows <- function(df, x, y, ...) {
  dense <- nrow(df) > 40
  geom_segment(
    data = df,
    aes(x = 0, y = 0, xend = .data[[x]], yend = .data[[y]]),
    ...,
    arrow = grid::arrow(
      length = unit(if (dense) 0.8 else 1.45, "mm"),
      type = "closed",
      angle = 22
    ),
    linewidth = if (dense) 0.21 else 0.36,
    alpha = if (dense) max(0.15, 3 / sqrt(nrow(df))) else 0.9,
    show.legend = FALSE
  )
}

.glyvis_loadings <- function(
  df,
  x,
  y,
  label_col,
  label = FALSE,
  top_n = NULL,
  ...
) {
  df <- .glyvis_top(df, df[[x]]^2 + df[[y]]^2, top_n)
  p <- .glyvis_plot(df, x, y, ...)
  p <- p + .glyvis_arrows(p$data, x, y)
  .glyvis_labels(
    p,
    .glyvis_label_data(df, x, y, label_col),
    label,
    arrows = TRUE
  )
}

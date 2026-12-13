.glyvis_plot <- function(
  df,
  x,
  y,
  group = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL,
  title_width = NULL,
  ...
) {
  rlang::check_dots_empty()
  style <- theme_glyvis(fontsize, family)
  colours <- .glyvis_colours(if (!is.null(group)) df[[group]], palette)
  if (is.null(group)) {
    p <- tidyplots::tidyplot(
      df,
      x = !!rlang::sym(x),
      y = !!rlang::sym(y),
      width = width,
      height = height
    )
  } else {
    p <- tidyplots::tidyplot(
      df,
      x = !!rlang::sym(x),
      y = !!rlang::sym(y),
      color = !!rlang::sym(group),
      width = width,
      height = height
    )
  }
  # A complete theme resets tidyplots' panel dimensions. Restore them after
  # applying the theme so adjust_size() and save_plot() still work as usual.
  p <- tidyplots::adjust_size(p + style)
  p <- tidyplots::adjust_colors(
    p,
    colours,
    downsample = "first",
    labels = identity
  )
  if (is.character(title) && length(title) == 1L && !is.na(title)) {
    if (is.null(title_width)) {
      title_width <- p$tidyplot$width
    }
    if (is.na(title_width)) {
      title_width <- 65
    }
    title <- .glyvis_fit_text(
      title,
      title_width,
      style$plot.title$size,
      family,
      "bold"
    )
  }
  p <- p + labs(title = title, colour = NULL, fill = NULL)
  .glyvis_legend(p, if (!is.null(group)) df[[group]])
}

.glyvis_boxplot <- function(
  df,
  x,
  value,
  group,
  points = TRUE,
  point_position = "beside",
  ...
) {
  checkmate::assert_flag(points)
  checkmate::assert_choice(point_position, c("beside", "overlay"))
  beside <- points && point_position == "beside"
  p <- .glyvis_plot(df, x, value, group, ...) +
    geom_boxplot(
      width = if (beside) 0.36 else 0.58,
      position = position_nudge(x = if (beside) -0.18 else 0),
      staplewidth = 0.45,
      linewidth = 0.34,
      median.linewidth = 0.58,
      alpha = 0.14,
      outlier.shape = if (points) NA else 19,
      outlier.size = 1.15,
      outlier.alpha = 0.85,
      na.rm = TRUE
    )
  if (points) {
    p <- p +
      geom_point(
        mapping = if (beside) {
          aes(x = stage(.data[[x]], after_scale = .data$x + 0.24))
        },
        position = position_jitter(
          width = if (beside) 0.13 else 0.16,
          height = 0,
          seed = 42
        ),
        shape = 21,
        colour = "white",
        stroke = 0.22,
        size = 1.35,
        alpha = 0.73,
        show.legend = FALSE,
        na.rm = TRUE
      )
  }
  p + theme(legend.position = "none", panel.grid.major.y = .glyvis_grid())
}

.glyvis_top <- function(df, score, top_n) {
  if (is.null(top_n)) {
    return(df)
  }
  checkmate::assert_count(top_n, positive = TRUE)
  df[
    utils::head(order(score, decreasing = TRUE, na.last = NA), top_n),
    ,
    drop = FALSE
  ]
}

# Reserve the middle of the volcano only if all requested labels will fit
# above the unselected points. Neither the observations nor the cutoffs move.
.glyvis_volcano_column <- function(p, data, cutoffs) {
  selected <- !is.na(data$label) & nzchar(data$label)
  width <- p$tidyplot$width
  height <- p$tidyplot$height
  if (
    !any(selected) ||
      is.na(width) ||
      is.na(height) ||
      any(!is.finite(data$x) | !is.finite(data$y)) ||
      any(abs(data$x[selected]) <= cutoffs[1] | data$y[selected] <= cutoffs[2])
  ) {
    return(NULL)
  }
  # The symmetric x axis includes 15% expansion on each side.
  space <- width * cutoffs[1] / (1.3 * max(abs(data$x))) - 2
  size <- p$theme$axis.text$size
  chars <- floor(space / (0.56 * size / .pt))
  if (chars < 9) {
    return(NULL)
  }
  labels <- .glyvis_wrap(data$label, chars)
  extent <- .glyvis_text_mm(labels[selected], size, p$theme$text$family)
  floor_y <- max(cutoffs[2], data$y[abs(data$x) <= cutoffs[1]])
  top <- max(data$y)
  available <- height * (1.16 * top - floor_y) / (1.20 * top)
  if (
    max(extent["width", ]) <= space &&
      min(data$y[selected]) > floor_y &&
      sum(extent["height", ] + 2.5) < available
  ) {
    labels
  }
}

.glyvis_volcano <- function(
  df,
  p_col,
  log2fc_col,
  p_cutoff,
  log2fc_cutoff,
  label = FALSE,
  id_col = "variable",
  point_size = 1.5,
  alpha = 0.7,
  palette = NULL,
  ...
) {
  checkmate::assert_number(p_cutoff, lower = 0, upper = 1)
  checkmate::assert_number(log2fc_cutoff, lower = 0)
  if (all(is.na(df[[log2fc_col]]))) {
    cli::cli_abort(
      c(
        "Cannot draw a volcano plot without any available log2 fold changes.",
        "i" = "The selected result has no non-missing {.field {log2fc_col}} values.",
        "i" = "Fold changes are unavailable for {.val logx} results and unlogged raw-scale limma analyses.",
        "i" = "Use differential results with valid log2 fold changes; native estimates cannot replace them."
      ),
      class = "glyvis_missing_log2fc"
    )
  }
  values <- .glyvis_p_scores(df, p_col, p_cutoff)
  df <- values$data
  df$status <- ifelse(
    df[[p_col]] < p_cutoff & df[[log2fc_col]] > log2fc_cutoff,
    "Up",
    ifelse(
      df[[p_col]] < p_cutoff & df[[log2fc_col]] < -log2fc_cutoff,
      "Down",
      "Unchanged"
    )
  )
  df$status[is.na(df[[p_col]]) | is.na(df[[log2fc_col]])] <- NA_character_
  df$status <- factor(df$status, levels = c("Down", "Unchanged", "Up"))
  if (is.null(palette)) {
    palette <- .glyvis_signed(levels(df$status))
  }
  p <- .glyvis_scatter(
    df,
    log2fc_col,
    values$score,
    "status",
    shapes = FALSE,
    label_col = id_col,
    label = FALSE,
    point_size = point_size,
    alpha = alpha,
    palette = palette,
    ...
  )
  # A grey point can miss either threshold. Avoid claiming no change.
  counts <- table(df$status)
  display <- c(Down = "Down", Unchanged = "Other", Up = "Up")
  for (name in c("colour", "fill")) {
    scale <- p$scales$get_scales(name)
    scale$na.translate <- FALSE
  }
  visible <- names(counts)[counts > 0]
  labels <- stats::setNames(
    sprintf("%s (%d)", display[visible], counts[visible]),
    visible
  )
  p <- .glyvis_legend(p, df$status, key_width = 2.5, labels = labels)
  x_axis <- p$scales$get_scales("x")
  annotated <- !identical(label, FALSE)
  if (annotated) {
    x_axis$expand <- expansion(mult = 0.15)
  }
  x_axis$limits <- function(x) {
    bound <- max(abs(x), na.rm = TRUE)
    if (!is.finite(bound) || bound == 0) {
      bound <- 1
    }
    c(-bound, bound)
  }
  y_axis <- p$scales$get_scales("y")
  y_axis$limits <- function(y) range(0, y, finite = TRUE)
  y_axis$expand <- expansion(mult = c(0.04, if (annotated) 0.16 else 0.08))
  p <- p +
    geom_vline(
      xintercept = unique(c(-log2fc_cutoff, log2fc_cutoff)),
      colour = "#788796",
      linewidth = 0.28,
      linetype = "42"
    )
  if (p_cutoff > 0) {
    p <- p + .glyvis_hline(-log10(p_cutoff))
  }
  if (annotated) {
    p <- .glyvis_labels(
      p,
      .glyvis_label_data(df, log2fc_col, values$score, id_col),
      label,
      cutoffs = c(log2fc_cutoff, -log10(p_cutoff))
    )
  }
  p +
    labs(
      x = expression(log[2] ~ "fold change"),
      y = .glyvis_p_label(p_col),
      caption = values$caption
    )
}

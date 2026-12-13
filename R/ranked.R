# Plot every observation. If full identifiers cannot fit even at a compact
# line spacing, use rank ticks instead of overprinting or slicing the data.
.glyvis_ranked <- function(
  df,
  id,
  score,
  group = NULL,
  height = NULL,
  fontsize = 9,
  ...
) {
  levels <- unique(df[[id]][order(df[[score]], na.last = FALSE)])
  df[[id]] <- factor(df[[id]], levels = levels)
  n <- length(levels)
  line_mm <- fontsize / .pt * 1.35
  if (is.null(height) && n <= 20L) {
    height <- max(36, (n + 0.4) * max(5, line_mm))
  }
  p <- .glyvis_plot(
    df,
    id,
    score,
    group,
    height = height,
    fontsize = fontsize,
    ...
  )
  room <- p$tidyplot$height
  if (is.na(room)) {
    room <- 85
  }
  dense <- n * line_mm > room
  axis <- p$scales$get_scales("x")
  if (dense) {
    axis$expand <- expansion(add = max(0.6, n / room * 0.9))
    ranks <- unique(c(1, pretty(c(1, n), n = 5)))
    ranks <- ranks[ranks >= 1 & ranks <= n]
    axis$breaks <- levels[n + 1 - ranks]
    axis$labels <- as.character(ranks)
  } else {
    axis$labels <- identity
  }
  p +
    coord_flip() +
    labs(x = if (dense) "Variable rank" else NULL) +
    theme(
      axis.line.y = element_blank(),
      axis.ticks.y = element_blank(),
      panel.grid.major.x = .glyvis_grid()
    )
}

.glyvis_dotchart <- function(
  df,
  x,
  y,
  cutoff,
  top_n = NULL,
  palette = NULL,
  show_ci = FALSE,
  ...
) {
  df <- .glyvis_top(df, df[[y]], top_n)
  df$candidate <- factor(
    df$candidate,
    levels = c(FALSE, TRUE),
    labels = c("Below cutoff", "Selected")
  )
  if (is.null(palette)) {
    palette <- stats::setNames(
      c(.glyvis_neutral, glyvis_colors[1]),
      levels(df$candidate)
    )
  }
  p <- .glyvis_ranked(df, x, y, "candidate", palette = palette, ...)
  for (name in c("colour", "fill")) {
    scale <- p$scales$get_scales(name)
    scale$labels <- function(x) ifelse(x == "Below cutoff", "Not selected", x)
  }
  axis <- p$scales$get_scales("y")
  axis$expand <- expansion(mult = c(0.035, 0.06))
  axis$limits <- if (y == "auc") {
    c(0, 1)
  } else {
    function(x) range(0, x, finite = TRUE)
  }
  if (is.finite(cutoff)) {
    p <- p + .glyvis_hline(cutoff)
  }
  height <- p$tidyplot$height
  if (is.na(height)) {
    height <- 85
  }
  if (is.null(show_ci)) {
    show_ci <- 3 * nrow(df) <= height
  }
  if (show_ci && all(c("auc_ci_low", "auc_ci_high") %in% names(df))) {
    ok <- is.finite(df$auc_ci_low) & is.finite(df$auc_ci_high)
    if (any(ok)) {
      p <- p +
        geom_errorbar(
          data = p$data[ok, , drop = FALSE],
          aes(ymin = .data$auc_ci_low, ymax = .data$auc_ci_high),
          width = 0.3,
          linewidth = min(0.35, max(0.12, 0.35 * height / nrow(df))),
          show.legend = FALSE
        ) +
        labs(caption = "Whiskers show 95% confidence intervals.")
    }
  }
  size <- if (nrow(df) > 40) max(0.6, 10 / sqrt(nrow(df))) else 2.3
  p +
    geom_point(shape = 21, size = size, stroke = 0.2) +
    guides(colour = guide_legend(override.aes = list(size = 2.3)))
}

.glyvis_hline <- function(y) {
  geom_hline(
    yintercept = y,
    linetype = "42",
    colour = "#788796",
    linewidth = 0.28
  )
}

.glyvis_barplot <- function(df, x, y, ordered = FALSE, top_n = NULL, ...) {
  df <- .glyvis_top(df, df[[y]], top_n)
  if (ordered) {
    p <- .glyvis_ranked(df, x, y, ...)
  } else {
    df[[x]] <- factor(df[[x]], levels = unique(df[[x]]))
    p <- .glyvis_plot(df, x, y, ...) +
      theme(panel.grid.major.y = .glyvis_grid(), axis.ticks.x = element_blank())
    axis <- p$scales$get_scales("x")
    if (y == "variance") {
      # The title already says "Principal component".
      axis$labels <- function(x) sub("^PC", "", x)
    }
    if (nrow(df) > 12L) {
      keep <- unique(c(1, pretty(c(1, nrow(df)), n = 6)))
      axis$breaks <- as.character(df[[x]][keep[keep > 0 & keep <= nrow(df)]])
    }
  }
  value <- p$scales$get_scales("y")
  value$expand <- expansion(mult = c(0, 0.07))
  if (y == "prop_var_explained") {
    value$labels <- scales::label_percent()
  }
  width <- min(0.66, (nrow(df) + 0.2) * 0.16)
  p + geom_col(width = width, colour = NA, show.legend = FALSE)
}

.glyvis_p_label <- function(p_col) {
  if (p_col == "p_adj") {
    expression(-log[10] ~ "adjusted" ~ italic(P))
  } else {
    expression(-log[10] ~ "raw" ~ italic(P))
  }
}

.glyvis_p_scores <- function(df, p_col, cutoff) {
  checkmate::assert_choice(p_col, c("p_val", "p_adj"))
  checkmate::assert_number(cutoff, lower = 0, upper = 1)
  if (!p_col %in% names(df)) {
    cli::cli_abort("Missing p-value column {.field {p_col}}.")
  }
  p <- df[[p_col]]
  checkmate::assert_numeric(p, lower = 0, upper = 1)
  zero <- which(p == 0)
  # Keep the legacy finite score in the data, but do not compress an entire
  # panel to accommodate the machine lower bound when a P is reported as 0.
  df$neglog10p <- -log10(replace(p, zero, .Machine$double.xmin))
  score <- "neglog10p"
  caption <- NULL
  if (length(zero)) {
    score <- make.unique(c(names(df), ".display_score"))[ncol(df) + 1L]
    position <- max(
      c(0, -log10(p[p > 0]), if (cutoff > 0) -log10(cutoff)),
      na.rm = TRUE
    ) +
      1
    df[[score]] <- replace(df$neglog10p, zero, position)
    caption <- sprintf("Reported P = 0 shown at %.6g.", position)
  }
  list(data = df, score = score, caption = caption)
}

.glyvis_p_chart <- function(df, id, p_cutoff, p_col, ..., top_n = NULL) {
  checkmate::assert_number(p_cutoff, lower = 0, upper = 1)
  values <- .glyvis_p_scores(df, p_col, p_cutoff)
  df <- values$data
  df$candidate <- df[[p_col]] < p_cutoff
  .glyvis_dotchart(
    df,
    id,
    values$score,
    cutoff = -log10(p_cutoff),
    top_n = top_n,
    ...
  ) +
    labs(y = .glyvis_p_label(p_col), caption = values$caption)
}

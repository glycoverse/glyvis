# Keep data coordinates in their original units. One multiplier in the title
# covers both tick labels and direct annotations, including mirrored bars.
.glyvis_quantity <- function(values, weight, title) {
  count <- weight == "equal"
  peak <- max(values)
  divisor <- 1
  if (!count && peak > 0 && (peak >= 1e4 || peak < 0.01)) {
    power <- max(-306, 3 * floor(log10(peak) / 3))
    divisor <- 10^power
    title <- bquote(.(title) ~ "(" * "\u00d7" * 10^.(power) * ")")
  }
  scaled <- values / divisor
  text <- if (count) {
    format(values, big.mark = ",", scientific = FALSE, trim = TRUE)
  } else {
    vapply(
      scaled,
      function(x) {
        if (x == 0) {
          return("0")
        }
        if (x < 0.001) {
          return("<0.001")
        }
        digits <- if (x < 1) {
          3
        } else if (x < 100) {
          2
        } else if (x < 1000) {
          1
        } else {
          0
        }
        formatC(x, format = "f", digits = digits)
      },
      character(1)
    )
  }
  ticks <- function(x) {
    scales::label_number(big.mark = ",", accuracy = if (count) 1)(
      abs(x) / divisor
    )
  }
  breaks <- function(limits) {
    x <- scales::breaks_extended(n = 5)(limits)
    if (count) {
      x <- x[x == floor(x)]
    }
    x
  }
  list(title = title, text = text, ticks = ticks, breaks = breaks)
}

.glyvis_count_bars <- function(
  df,
  weight,
  xlab,
  ylab,
  label,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL,
  ...
) {
  checkmate::assert_flag(label)
  checkmate::assert_number(fontsize, lower = 1, finite = TRUE)
  cartoon <- "glycan_structure" %in% names(df)
  quantity <- .glyvis_quantity(df$value, weight, ylab)
  type_size <- fontsize * 0.82
  n <- nrow(df)
  category <- as.character(df$category)
  if (is.null(width)) {
    spacing <- max(
      7 * fontsize / 9,
      .glyvis_text_mm(category, fontsize * 0.88, family)["width", ] + 1,
      if (label) {
        .glyvis_text_mm(quantity$text, type_size, family)["width", ] + 2.25
      }
    )
    width <- max(50, (n + 0.2) * spacing)
  }
  if (is.null(height)) {
    title_width <- .glyvis_text_mm(ylab, fontsize, family)["width", ] +
      if (is.language(quantity$title)) 4.5 * fontsize / .pt else 0
    height <- max(if (cartoon) 58 else 44, title_width + 1)
  }
  panel_width <- if (is.na(width)) 65 else width
  panel_height <- if (is.na(height)) 50 else height
  text_space <- if (label) min(panel_height * 0.2, type_size / .pt + 1.8) else 0
  top_space <- text_space + 1.5
  if (cartoon) {
    dimensions <- .glyvis_cartoon_mm(df$glycan_structure, "up")
    cartoon_size <- min(
      0.22,
      0.86 * panel_width / (n + 0.2) / max(dimensions["width", ]),
      0.45 * panel_height / max(dimensions["height", ])
    )
    top_space <- top_space + dimensions["height", ] * cartoon_size + 1
  }
  # Solve for the upper limit so annotations fit in physical units, including
  # short bars with motifs taller than those above the highest bar.
  upper <- max(df$value / (1 - pmin(0.85, top_space / panel_height)))
  if (upper == 0) {
    upper <- 1
  }
  if (cartoon) {
    df$cartoon_y <- df$value + upper * (text_space + 1) / panel_height
  }
  p <- .glyvis_plot(
    df,
    "category",
    "value",
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette,
    ...
  )
  x_axis <- p$scales$get_scales("x")
  x_axis$labels <- function(x) ifelse(x == ">=8", "8+", x)
  y_axis <- p$scales$get_scales("y")
  y_axis$limits <- c(0, upper)
  y_axis$expand <- expansion(mult = 0)
  y_axis$breaks <- if (any(df$value > 0)) quantity$breaks else 0
  y_axis$labels <- quantity$ticks
  p <- p +
    geom_col(
      fill = .glyvis_colours(NULL, palette),
      colour = NA,
      width = 0.66,
      show.legend = FALSE
    ) +
    labs(x = xlab, y = quantity$title) +
    theme(
      axis.ticks.x = element_blank(),
      panel.grid.major.y = .glyvis_grid(),
      legend.position = "none"
    )
  if (cartoon) {
    p <- p +
      glydraw::geom_glycan(
        aes(y = .data$cartoon_y, structure = .data$glycan_structure),
        orient = "up",
        vjust = 0,
        size = cartoon_size,
        show_linkage = FALSE,
        show.legend = FALSE
      )
  }
  if (label) {
    labels <- data.frame(
      category = df$category,
      label = quantity$text,
      y = df$value + upper * text_space / (2 * panel_height)
    )
    p <- p +
      geom_label(
        data = labels,
        label.padding = unit(0.25, "mm"),
        linewidth = 0,
        fill = "white",
        aes(x = .data$category, y = .data$y, label = .data$label),
        family = family,
        size = type_size / .pt,
        colour = .glyvis_ink,
        inherit.aes = FALSE
      )
  }
  p
}

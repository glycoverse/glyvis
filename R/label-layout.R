.glyvis_text_mm <- function(labels, fontsize, family, face = "plain") {
  # Measuring text in a script must not open an implicit Rplots.pdf.
  if (grDevices::dev.cur() == 1L) {
    grDevices::pdf(NULL)
    on.exit(grDevices::dev.off())
  }
  style <- grid::gpar(
    fontsize = fontsize,
    fontfamily = family,
    fontface = face,
    lineheight = 1
  )
  vapply(
    labels,
    function(x) {
      grob <- grid::textGrob(x, gp = style)
      c(
        width = grid::convertWidth(grid::grobWidth(grob), "mm", TRUE),
        height = grid::convertHeight(grid::grobHeight(grob), "mm", TRUE)
      )
    },
    numeric(2)
  )
}

# Fit titles and identifier keys at their displayed size. Break only the
# displayed copy and retain any deliberate line breaks.
.glyvis_fit_text <- function(labels, width, fontsize, family, face = "plain") {
  result <- labels
  chars <- max(nchar(labels))
  if (chars * fontsize / .pt <= width) {
    return(labels)
  }
  while (chars > 1L) {
    span <- max(.glyvis_text_mm(result, fontsize, family, face)["width", ])
    if (span <= width) {
      break
    }
    chars <- max(1L, floor(chars * 0.96 * width / span))
    result <- .glyvis_wrap(labels, chars)
  }
  result
}

# A numbered key keeps full IDs searchable and printable when two or more
# long labels would cover the plotted points. Leave scientific captions intact.
.glyvis_id_key <- function(p, labels, width) {
  size <- p$theme$axis.text$size
  digits <- nchar(length(labels))
  lines <- .glyvis_fit_text(
    labels,
    max(10, width - (digits + 1.5) * size / .pt),
    size,
    p$theme$text$family
  )
  prefix <- sprintf("%*d    ", digits, seq_along(labels))
  indent <- paste0("\n", strrep(" ", 4 + 2 * digits))
  key <- paste0(prefix, gsub("\n", indent, lines, fixed = TRUE))
  p +
    labs(caption = paste(c(key, p$labels$caption), collapse = "\n")) +
    theme(plot.caption = element_text(lineheight = 1.22, colour = .glyvis_ink))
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

.glyvis_label_data <- function(df, x, y, id) {
  data.frame(x = df[[x]], y = df[[y]], label = as.character(df[[id]]))
}

.glyvis_labels <- function(p, data, label, cutoffs = NULL, arrows = FALSE) {
  if (identical(label, FALSE)) {
    return(p)
  }
  if (is.character(label)) {
    checkmate::assert_character(label, any.missing = FALSE)
    checkmate::assert_subset(label, choices = data$label)
    # Keep other points in the repulsion calculation without labelling them.
    data$label[!data$label %in% label] <- ""
  } else {
    checkmate::assert_flag(label)
  }
  size <- p$theme$axis.text$size
  width <- p$tidyplot$width
  if (is.na(width)) {
    width <- 65
  }
  # Use a common label column when significant hits leave clear space
  # between the two fold-change guides. Otherwise repel locally.
  column <- if (!is.null(cutoffs)) {
    .glyvis_volcano_column(p, data, cutoffs)
  }
  data$label[is.na(data$label) | !is.finite(data$x) | !is.finite(data$y)] <- ""
  selected <- which(nzchar(data$label))
  indexed <- is.null(column) &&
    length(selected) %in% 2:12 &&
    any(nchar(data$label[selected]) * 0.56 * size / .pt > width * 0.4)
  if (!is.null(column)) {
    data$label <- column
  } else if (indexed) {
    p <- .glyvis_id_key(p, data$label[selected], width)
    data$label[selected] <- as.character(seq_along(selected))
  } else {
    data$label <- .glyvis_wrap(data$label, max(10, floor(width * .pt / size)))
  }
  geom <- if (!is.null(cutoffs) && is.null(column) && !indexed) {
    function(...) {
      ggrepel::geom_label_repel(
        ...,
        fill = "white",
        linewidth = 0,
        label.padding = unit(0.35, "mm"),
        label.r = unit(0, "mm")
      )
    }
  } else {
    ggrepel::geom_text_repel
  }
  dx <- dy <- 0
  if (!is.null(column)) {
    dx <- ifelse(nzchar(column), -data$x, 0)
  } else if (indexed && arrows) {
    # Continue the arrow directions so the small keys clear the arrowheads.
    dx <- ifelse(nzchar(data$label), 0.15 * data$x, 0)
    dy <- ifelse(nzchar(data$label), 0.15 * data$y, 0)
    for (axis in c("x", "y")) {
      scale <- p$scales$get_scales(axis)
      scale$expand <- expansion(mult = 0.12)
    }
  }
  p +
    geom(
      data = data,
      aes(x = .data$x, y = .data$y, label = .data$label),
      inherit.aes = FALSE,
      show.legend = FALSE,
      colour = .glyvis_ink,
      family = p$theme$text$family,
      size = size / .pt,
      fontface = if (indexed) "bold" else "plain",
      lineheight = 0.95,
      direction = if (is.null(column)) "both" else "y",
      nudge_x = dx,
      nudge_y = dy,
      segment.colour = if (is.null(column) && !indexed) {
        .glyvis_neutral
      } else {
        .glyvis_muted
      },
      segment.size = 0.23,
      box.padding = 0.3,
      point.padding = 0.25,
      min.segment.length = 0.25,
      max.overlaps = if (indexed) Inf else 20,
      seed = 42
    )
}

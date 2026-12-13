#' The glyvis theme and colour palettes
#'
#' Use the same typography and colours as glyvis in companion ggplot2 panels.
#' The theme leaves plot dimensions and data scales to the caller.
#'
#' @param base_size Base type size in points.
#' @param base_family Font family passed to the graphics device.
#' @param grid Which major grid lines to draw. `"x"` draws vertical lines at
#'   x breaks and `"y"` draws horizontal lines at y breaks.
#' @param n Number of colours. `NULL` returns all anchors. Discrete palettes
#'   keep the first colours fixed as groups are added. For continuous palettes,
#'   colours are interpolated in Lab space.
#' @param type Use `"discrete"` for groups, `"diverging"` for signed values
#'   with a meaningful centre, or `"sequential"` for ordered magnitudes.
#' @returns `theme_glyvis()` returns a complete ggplot2 theme.
#'   `glyvis_palette()` returns a character vector of hex colours.
#' @seealso [glyvis_plot_options]
#' @examples
#' groups <- c("Control", "Treatment")
#' colours <- stats::setNames(glyvis_palette(2), groups)
#' df <- data.frame(x = 1:4, y = c(2, 4, 3, 5), group = rep(groups, 2))
#' ggplot2::ggplot(df, ggplot2::aes(x, y, colour = group)) +
#'   ggplot2::geom_point(size = 2) +
#'   ggplot2::scale_colour_manual(values = colours) +
#'   theme_glyvis()
#' glyvis_palette(7, type = "diverging")
#' @export
theme_glyvis <- function(
  base_size = 9,
  base_family = "sans",
  grid = c("none", "x", "y", "both")
) {
  checkmate::assert_number(base_size, lower = 1, finite = TRUE)
  checkmate::assert_string(base_family)
  grid <- match.arg(grid)
  rule <- element_line(colour = .glyvis_ink, linewidth = 0.27, lineend = "butt")
  small <- base_size * 0.88
  theme_classic(
    base_size = base_size,
    base_family = base_family,
    ink = .glyvis_ink,
    paper = "white",
    accent = glyvis_colors[1]
  ) +
    theme(
      axis.line = rule,
      axis.ticks = rule,
      axis.ticks.length = unit(1.1, "mm"),
      axis.text = element_text(size = small, colour = .glyvis_ink),
      axis.text.x = element_text(margin = margin(t = 2.5)),
      axis.text.y = element_text(margin = margin(r = 2.5)),
      axis.title = element_text(size = base_size),
      axis.title.x = element_text(margin = margin(t = 5)),
      axis.title.y = element_text(margin = margin(r = 5)),
      panel.grid.major.x = if (grid %in% c("x", "both")) .glyvis_grid(),
      panel.grid.major.y = if (grid %in% c("y", "both")) .glyvis_grid(),
      panel.spacing = unit(4, "mm"),
      strip.background = element_blank(),
      strip.text = element_text(
        size = small,
        colour = .glyvis_ink,
        face = "bold",
        lineheight = 1,
        margin = margin(2, 0, 4, 0)
      ),
      legend.position = "bottom",
      legend.background = element_blank(),
      legend.key = element_blank(),
      legend.key.size = unit(4, "mm"),
      legend.key.spacing.x = unit(2, "mm"),
      legend.key.spacing.y = unit(0.6, "mm"),
      legend.box.spacing = unit(2, "mm"),
      legend.spacing = unit(1.5, "mm"),
      legend.margin = margin(0, 0, 0, 0),
      legend.title = element_text(size = small, face = "bold"),
      legend.text = element_text(size = small, lineheight = 1),
      plot.background = element_rect(fill = "white", colour = NA),
      plot.title.position = "plot",
      plot.title = element_text(
        size = base_size * 1.2,
        face = "bold",
        hjust = 0,
        margin = margin(b = 5)
      ),
      plot.subtitle = element_text(
        size = base_size,
        hjust = 0,
        margin = margin(b = 5)
      ),
      plot.caption.position = "plot",
      plot.caption = element_text(
        size = small,
        colour = .glyvis_muted,
        hjust = 0,
        lineheight = 1.1,
        margin = margin(t = 5)
      ),
      plot.margin = margin(6, 8, 6, 6)
    )
}

#' @rdname theme_glyvis
#' @export
glyvis_palette <- function(
  n = NULL,
  type = c("discrete", "diverging", "sequential")
) {
  type <- match.arg(type)
  checkmate::assert_count(n, positive = TRUE, null.ok = TRUE)
  anchors <- switch(
    type,
    discrete = glyvis_colors,
    diverging = c("#295B92", "#89B6D9", "#F8F8F6", "#E99D83", "#AE392F"),
    sequential = c("#F3F7FB", "#BDDDE4", "#62A9BB", "#3173A1", "#183B69")
  )
  if (is.null(n) || n == length(anchors)) {
    return(anchors)
  }
  if (type != "discrete") {
    return(grDevices::colorRampPalette(anchors, space = "Lab")(n))
  }
  if (n <= length(anchors)) {
    return(anchors[seq_len(n)])
  }
  # Add hues in a stable order, without interpolating between unrelated groups.
  i <- seq_len(n - length(anchors))
  c(
    anchors,
    grDevices::hcl(
      h = (i * 137.508 + 40) %% 360,
      c = 55,
      l = 53 + 14 * (i %% 2)
    )
  )
}

glyvis_colors <- c(
  "#3068A1",
  "#CF5C39",
  "#168577",
  "#8461A5",
  "#BC8428",
  "#439BC1",
  "#B6537E",
  "#73913D",
  "#495879",
  "#9A6047"
)
.glyvis_ink <- "#232F3C"
.glyvis_muted <- "#536372"
.glyvis_neutral <- "#A7B3BE"
.glyvis_grid <- function() element_line(colour = "#E3E9EE", linewidth = 0.22)
.glyvis_signed <- function(levels) {
  stats::setNames(
    c(glyvis_colors[1], .glyvis_neutral, glyvis_colors[2]),
    levels
  )
}

.glyvis_colours <- function(group, palette) {
  checkmate::assert_character(
    palette,
    min.len = 1L,
    any.missing = FALSE,
    null.ok = TRUE
  )
  if (is.null(group)) {
    return(if (is.null(palette)) glyvis_colors[1] else unname(palette[1]))
  }
  if (is.numeric(group)) {
    if (is.null(palette)) {
      return(glyvis_palette(type = "sequential"))
    }
    if (length(palette) == 1L) {
      return(c("white", palette))
    }
    return(palette)
  }
  if (!is.null(palette)) {
    return(palette)
  }
  if (is.factor(group) && nlevels(group)) {
    return(stats::setNames(glyvis_palette(nlevels(group)), levels(group)))
  }
  glyvis_palette(max(1L, length(unique(group))))
}

# Estimate a compact guide layout from the longest key, keeping long glycan
# identifiers intact whenever possible. Only the display labels are wrapped.
.glyvis_keys <- function(p, group, key_width = 5, labels = NULL) {
  if (is.null(labels)) {
    labels <- unique(as.character(group))
    names(labels) <- labels
  }
  width <- p$tidyplot$width
  if (is.na(width)) {
    width <- 60
  }
  char_mm <- p$theme$legend.text$size / .pt * 0.57
  available <- max(8, floor((width + 3 - key_width) / char_mm))
  widths <- key_width + 3 + nchar(labels, keepNA = FALSE) * char_mm
  columns <- if (sum(widths) <= width + 8) {
    length(labels)
  } else {
    floor(width / max(widths))
  }
  list(
    ncol = max(1, columns),
    labels = function(x) {
      text <- labels[as.character(x)]
      text[is.na(x)] <- "Missing"
      .glyvis_wrap(text, available)
    }
  )
}

.glyvis_legend <- function(p, group, key_width = 5, labels = NULL) {
  if (is.null(group) || is.numeric(group)) {
    return(p)
  }
  keys <- .glyvis_keys(p, group, key_width, labels)
  guide <- guide_legend(ncol = keys$ncol)
  for (name in c("colour", "fill")) {
    scale <- p$scales$get_scales(name)
    scale$labels <- keys$labels
  }
  p + guides(colour = guide, fill = guide)
}

.glyvis_wrap <- function(x, width = 24) {
  vapply(
    as.character(x),
    function(text) {
      if (is.na(text) || nchar(text) <= width) {
        return(text)
      }
      if (grepl("\n", text, fixed = TRUE)) {
        pieces <- strsplit(text, "\n", fixed = TRUE)[[1L]]
        return(paste(.glyvis_wrap(pieces, width), collapse = "\n"))
      }
      lines <- character()
      # Prefer word boundaries, complete monosaccharides and site delimiters.
      while (nchar(text) > width) {
        chunk <- substr(text, 1L, width)
        ends <- gregexpr("[ )/_-]", chunk)[[1L]]
        split <- max(ends)
        if (split < width / 2 && !endsWith(substr(chunk, 1, split), ")")) {
          split <- width
        }
        lines <- c(lines, trimws(substr(text, 1, split)))
        text <- trimws(substring(text, split + 1L))
      }
      paste(c(lines, text), collapse = "\n")
    },
    character(1),
    USE.NAMES = FALSE
  )
}

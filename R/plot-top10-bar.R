#' Top ten glycans by site-specific glycoform count or abundance
#'
#' Draw mirrored horizontal bars with glycan cartoons at their outer ends.
#' The left side includes oligomannose; the right side excludes it. Each side
#' independently selects up to ten glycans, ranked from highest to lowest
#' from top to bottom, on a shared quantitative scale.
#'
#' @param x A [glyexp::GlycoproteomicSE()] with `glycan_structure`, `protein`,
#'   and `protein_site` row annotations and `glycan_type = "N"` in metadata.
#' @param weight Either `"equal"` (default), counting distinct combinations of
#'   protein, site, and glycan structure, or `"abundance"`, summing linear-scale
#'   glycoform abundances across all rows and samples. Duplicate measurements
#'   count once in equal mode and contribute their summed abundance otherwise.
#' @param label Show the numerical value between each bar and its glycan.
#'   `NULL` shows values on panels at least 90 mm wide.
#' @inheritParams glyvis_plot_options
#' @details
#'   Both sides use a common zero, unit and bar scale. Up to three ranks use
#'   a compact 50 mm square panel. Longer lists use a wider panel with space
#'   for the tallest neighbouring structures. Set dimensions when creating
#'   the plot so that the cartoons can be measured against the available area.
#'
#' @details
#' Classification uses [glydet::n_glycan_type()] with `merge_mannose = TRUE`:
#' oligomannose includes paucimannose and high-mannose. Missing structures and
#' structures without an N-glycan core are excluded with a warning; invalid
#' structures or ambiguous classifications raise an error.
#' Ties are resolved by canonical structure string. If fewer than ten glycans
#' are available, all are shown; an empty right side is labelled explicitly.
#'
#' Equal weighting uses annotations regardless of zero or missing abundance.
#' Abundance weighting requires non-negative finite values on a recorded raw
#' scale (missing scale metadata is treated as raw). Missing values are omitted;
#' all-zero or entirely missing eligible abundance raises an error. No
#' sample-wise normalization is applied.
#'
#' @returns A `tidyplot`, also inheriting from `ggplot`. Its `data` contains
#'   `glycan_structure`, `type`, `value`, `side`, and `rank`. Values are always
#'   non-negative; `signed_value` gives their mirrored plotting coordinates.
#' @examples
#' if (all(vapply(c("glydet", "glydraw", "glymotif", "glyparse", "glyrepr"),
#'                requireNamespace, logical(1), quietly = TRUE))) {
#'   plot_top10_bar(glyexp::real_experiment)
#'   plot_top10_bar(glyexp::real_experiment, weight = "abundance")
#' }
#' @export
plot_top10_bar <- function(
  x,
  ...,
  weight = "equal",
  label = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  checkmate::assert_class(x, "GlycoproteomicSE")
  input <- .n_plot_input(x, weight)
  structures <- unique(input$structures)
  index <- match(input$structures, structures)
  values <- unname(rowsum(
    rowSums(input$abundance, na.rm = TRUE),
    index,
    reorder = FALSE
  )[, 1])
  type <- as.character(glydet::n_glycan_type(
    input$glycans[match(structures, input$structures)],
    merge_mannose = TRUE
  ))
  type[type == "oligo-mannose"] <- "oligomannose"
  if (anyNA(type) || any(!type %in% c("oligomannose", "hybrid", "complex"))) {
    cli::cli_abort("Some N-glycans could not be classified unambiguously.")
  }
  df <- tibble::tibble(
    glycan_structure = structures,
    type = type,
    value = values
  )
  df <- df[order(-df$value, df$glycan_structure), , drop = FALSE]
  sides <- c("Including oligomannose", "Excluding oligomannose")
  left <- utils::head(df, 10)
  right <- utils::head(df[df$type != "oligomannose", , drop = FALSE], 10)
  left$side <- rep(sides[1], nrow(left))
  right$side <- rep(sides[2], nrow(right))
  left$rank <- seq_len(nrow(left))
  right$rank <- seq_len(nrow(right))
  df <- dplyr::bind_rows(left, right)
  df$side <- factor(df$side, levels = sides)
  df$signed_value <- ifelse(df$side == sides[1], -df$value, df$value)
  .top10_bar_plot(
    df,
    weight,
    ...,
    label = label,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette
  )
}

.top10_bar_plot <- function(
  df,
  weight,
  label = NULL,
  width = NULL,
  height = NULL,
  title = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL,
  ...
) {
  # Both headings are displayed even if one ranking is empty.
  if (is.null(palette)) {
    palette <- glyvis_palette(2)
  }
  if (is.null(names(palette))) {
    palette <- stats::setNames(rep_len(palette, 2L), levels(df$side))
  }
  checkmate::assert_flag(label, null.ok = TRUE)
  checkmate::assert_number(fontsize, lower = 1, finite = TRUE)
  n <- max(df$rank)
  if (is.null(width)) {
    width <- if (n <= 3) 50 else 138
  }
  if (is.null(height)) {
    height <- if (n <= 3) 50 else 11 * (n + 1.4)
  }
  panel_width <- if (is.na(width)) 100 else width
  panel_height <- if (is.na(height)) 90 else height
  if (is.null(label)) {
    label <- panel_width >= 90
  }
  quantity <- .glyvis_quantity(
    df$value,
    weight,
    if (weight == "equal") {
      "Site-specific glycoform count"
    } else {
      "Pooled abundance"
    }
  )
  type_size <- 0.85 * fontsize
  dimensions <- .glyvis_cartoon_mm(df$glycan_structure)
  gap <- min(1.5, panel_width * 0.02)
  label_space <- if (label) {
    .glyvis_text_mm(quantity$text, type_size, family)["width", ] + gap
  } else {
    0
  }
  if (max(label_space) + 2 * gap > 0.32 * panel_width) {
    cli::cli_abort(
      "Increase {.arg width} or use {.code label = FALSE} to fit the cartoons."
    )
  }
  # A shared symbol size across both rankings. Reserve horizontal space for
  # labels and use the combined height of adjacent glycan pairs to fit rows.
  slot <- panel_height / (n + 1.4)
  h <- as.numeric(tapply(dimensions["height", ], df$rank, max))
  pair_height <- if (n > 1) max(h[-1] + h[-n]) else 2 * h
  cartoon_size <- min(
    0.19,
    1.28 * slot / max(h),
    1.85 * slot / pair_height,
    1.12 * slot / h[n],
    (0.36 * panel_width - max(label_space) - 2 * gap) /
      max(dimensions["width", ])
  )
  padding <- max(dimensions["width", ] * cartoon_size + label_space + 2 * gap)
  peak <- max(df$value)
  span <- 2 * peak / (1 - 2 * padding / panel_width)
  limits <- c(-0.5, 0.5) * span
  left <- df$side == levels(df$side)[1]
  direction <- ifelse(left, -1, 1)
  df$y <- -df$rank
  df$cartoon_x <- df$signed_value +
    direction * (gap + label_space) / panel_width * span
  df$cartoon_angle <- ifelse(left, 0, 180)
  p <- .glyvis_plot(
    df,
    "signed_value",
    "y",
    "side",
    width = width,
    height = height,
    title = title,
    fontsize = fontsize,
    family = family,
    palette = palette,
    ...
  )
  x_scale <- p$scales$get_scales("x")
  x_scale$limits <- limits
  x_scale$expand <- expansion(mult = 0)
  breaks <- pretty(c(0, peak), n = 3)
  breaks <- breaks[breaks > 0 & breaks <= peak]
  if (weight == "equal") {
    breaks <- breaks[breaks == floor(breaks)]
  }
  x_scale$breaks <- c(-rev(breaks), 0, breaks)
  x_scale$labels <- quantity$ticks
  y_scale <- p$scales$get_scales("y")
  y_scale$limits <- c(-n - 0.62, 0.78)
  y_scale$expand <- expansion(mult = 0)
  y_scale$breaks <- NULL
  headers <- levels(df$side)
  heading_size <- fontsize * if (panel_width < 75) 0.84 else 0.96
  if (
    max(.glyvis_text_mm(headers, heading_size, family, "bold")["width", ]) >
      panel_width * 0.46
  ) {
    headers <- sub(" ", "\n", headers)
  }
  headings <- tibble::tibble(
    x = limits / 2,
    y = 0.06,
    side = factor(levels(df$side), levels = levels(df$side)),
    label = headers
  )
  p <- p +
    geom_col(
      aes(fill = .data$side),
      colour = NA,
      orientation = "y",
      width = 0.58
    ) +
    glydraw::geom_glycan(
      aes(
        x = .data$cartoon_x,
        structure = .data$glycan_structure,
        angle = .data$cartoon_angle
      ),
      orient = "left",
      hjust = 1,
      size = cartoon_size,
      style = glydraw::style_glydraw(
        node_linewidth = 1.15,
        edge_linewidth = 1.1
      ),
      show_linkage = FALSE,
      show.legend = FALSE
    ) +
    annotate(
      "segment",
      x = 0,
      xend = 0,
      y = -n - 0.45,
      yend = -0.5,
      colour = .glyvis_ink,
      linewidth = 0.23
    ) +
    geom_text(
      data = headings,
      aes(x = .data$x, y = .data$y, label = .data$label, colour = .data$side),
      show.legend = FALSE,
      inherit.aes = FALSE,
      family = family,
      fontface = "bold",
      size = heading_size / .pt,
      lineheight = 1
    ) +
    labs(x = quantity$title, y = NULL) +
    theme(
      legend.position = "none",
      axis.line.y = element_blank(),
      axis.ticks.y = element_blank(),
      panel.grid = element_blank()
    )
  if (label) {
    values <- data.frame(
      x = df$signed_value + direction * gap / panel_width * span,
      y = df$y,
      label = quantity$text,
      hjust = as.numeric(left)
    )
    p <- p +
      geom_text(
        data = values,
        aes(x = .data$x, y = .data$y, label = .data$label, hjust = .data$hjust),
        inherit.aes = FALSE,
        size = type_size / .pt,
        colour = .glyvis_ink,
        family = family
      )
  }
  if (!any(!left)) {
    p <- p +
      annotate(
        "text",
        x = limits[2] / 2,
        y = -(n + 1) / 2,
        label = "No eligible\nglycans",
        family = family,
        colour = .glyvis_muted,
        size = type_size / .pt
      )
  }
  p
}

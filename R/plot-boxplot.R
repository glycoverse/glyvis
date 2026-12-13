#' Boxplot
#'
#' Draw a boxplot.
#' Currently supported data types:
#' - `SummarizedExperiment`: A [glyexp::GlycomicSE()],
#'   [glyexp::GlycoproteomicSE()], or other compatible container.
#'   Expression values are plotted, grouped by the group column, with
#'   scale-aware log transformation controlled by `log_transform`.
#'
#' @param x An object to be plotted.
#' @param points Whether to show observations as jittered points. Boxes show
#'   medians and quartiles with 1.5-IQR whiskers. Outliers are drawn separately
#'   only when `points = FALSE`. Points use reproducible horizontal jitter.
#'   Missing observations are omitted from both layers.
#' @param point_position Draw observations `"beside"` each box (default)
#'   to keep the median visible, or `"overlay"` them on the box.
#' @param ncol Number of facet columns. `NULL` uses a near-square layout.
#'   The `width` and `height` arguments apply to each panel.
#' @param label_width Width used to wrap facet labels without truncation.
#' @param scales Facet axis scales, passed to [ggplot2::facet_wrap()]. Defaults
#'   to `"free_y"`; use `"fixed"` for comparisons across facets.
#' @inheritParams glyvis_plot_options
#' @inheritParams glyvis_abundance_scale
#' @seealso [glyvis_abundance_scale] for scale metadata and compatibility rules.
#'
#' @returns A `tidyplot` object, also inheriting from `ggplot`.
#' @export
plot_boxplot <- function(
  x,
  ...,
  group_col = "group",
  ncol = NULL,
  label_width = 24,
  scales = "free_y",
  log_transform = NULL,
  points = TRUE,
  point_position = "beside",
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL,
  variables = NULL
) {
  rlang::check_dots_empty()
  UseMethod("plot_boxplot")
}

#' @rdname plot_boxplot
#' @param group_col A character string specifying the column name in `colData()`
#'   that contains group labels. Default is "group".
#' @param variables A character vector of row names to plot from a
#'   `SummarizedExperiment`. `NULL` (the default) plots all rows. Names must
#'   exist in `rownames(x)`. Matching rows retain their original order;
#'   repeated names in `variables` do not repeat rows. The 25-variable limit
#'   applies after selection.
#' @export
plot_boxplot.SummarizedExperiment <- function(
  x,
  ...,
  group_col = "group",
  ncol = NULL,
  label_width = 24,
  scales = "free_y",
  log_transform = NULL,
  variables = NULL,
  points = TRUE,
  point_position = "beside",
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  if (!is.null(variables)) {
    checkmate::assert_character(variables, any.missing = FALSE, min.len = 1L)
    missing_variables <- setdiff(variables, rownames(x))
    if (length(missing_variables) > 0L) {
      cli::cli_abort(
        "Can't find variables in row names: {.val {missing_variables}}."
      )
    }
    x <- x[rownames(x) %in% variables, , drop = FALSE]
  }
  .plot_exp_boxplot(
    x,
    group_col,
    ...,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette,
    points = points,
    point_position = point_position,
    ncol = ncol,
    label_width = label_width,
    scales = scales,
    log_transform = log_transform
  )
}

#' Internal function to plot boxplot
#' @param exp A `SummarizedExperiment` object.
#' @param group_col A character string specifying the column name in `colData()`
#'   that contains group labels. Default is "group".
#' @inheritParams glyvis_plot_options
#' @noRd
.plot_exp_boxplot <- function(
  exp,
  group_col,
  ncol = NULL,
  label_width = 24,
  scales = "free_y",
  width = NULL,
  height = NULL,
  ...,
  log_transform = NULL
) {
  # We don't want to plot too many variables.
  if (nrow(exp) > 25) {
    cli::cli_abort(c(
      "The number of variables must be less than or equal to 25 for boxplot.",
      "x" = "Current number of variables: {.val {nrow(exp)}}",
      "i" = "Consider filtering variables with conditions or using heatmap."
    ))
  }

  sample_info <- SummarizedExperiment::colData(exp)
  if (!group_col %in% colnames(sample_info)) {
    cli::cli_abort(c(
      "Can't find column {.field {group_col}} in `colData()`.",
      "i" = "Available columns: {.field {colnames(sample_info)}}"
    ))
  }

  transformation <- .resolve_plot_transformation(exp, log_transform)
  df <- .fortify_experiment(exp)
  # Select from colData before fortification repairs annotation collisions.
  plot_group <- make.unique(c(names(df), ".plot_group"))[[ncol(df) + 1L]]
  groups <- as.factor(sample_info[[group_col]])
  df[[plot_group]] <- rep(groups, times = nrow(exp))
  if (transformation$log_transform) {
    df$value <- log2(df$value + 1e-6)
  }

  n <- nrow(exp)
  if (is.null(ncol)) {
    ncol <- ceiling(sqrt(n))
  }
  checkmate::assert_count(ncol, positive = TRUE)
  checkmate::assert_count(label_width, positive = TRUE)
  group_ids <- unique(as.character(groups))
  if (is.null(width)) {
    width <- max(
      if (n <= 2) {
        50
      } else if (n <= 6) {
        42
      } else if (n <= 16) {
        34
      } else {
        28
      },
      7 * length(group_ids)
    )
  }
  if (is.null(height)) {
    height <- if (n <= 2) {
      46
    } else if (n <= 6) {
      38
    } else if (n <= 16) {
      31
    } else {
      27
    }
  }
  p <- .glyvis_boxplot(
    df,
    x = plot_group,
    value = "value",
    group = plot_group,
    width = width,
    height = height,
    title_width = width * min(n, ncol),
    ...
  )
  # Respect the original feature order without changing the fortified IDs.
  ids <- unique(df$.variable)
  space <- if (is.na(width)) 42 else width
  char_mm <- 0.59 * p$theme$strip.text$size / .pt
  wrap <- min(label_width, max(1, floor(space / char_mm)))
  if (
    max(nchar(group_ids, keepNA = FALSE)) * char_mm * length(group_ids) >
      space * 0.86
  ) {
    p <- p + guides(x = guide_axis(angle = 90))
  }
  p +
    labs(
      x = if (group_col != "group") group_col,
      y = .abundance_label(transformation, boxplot = TRUE)
    ) +
    facet_wrap(
      vars(.variable = factor(!!rlang::sym(".variable"), levels = !!ids)),
      scales = scales,
      ncol = ncol,
      labeller = as_labeller(function(x) .glyvis_wrap(x, wrap))
    )
}

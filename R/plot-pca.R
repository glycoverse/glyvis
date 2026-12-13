#' PCA Plot
#'
#' Draw a PCA scores plot.
#' Currently supported data types:
#' - `glystats_pca_res`: Result from [glystats::gly_pca()].
#' - `SummarizedExperiment`: A [glyexp::GlycomicSE()],
#'   [glyexp::GlycoproteomicSE()], or other compatible container.
#'   PCA analysis is first performed using [glystats::gly_pca()],
#'   then the result is plotted.
#'
#' @param x An object to be plotted.
#' @param type The type of plot, one of "screeplot", "individual", "variables", or "biplot".
#' @param groups A factor or character vector specifying group membership for each sample.
#'   If provided, the plot will be colored by group.
#'   Only applicable to "individual" and "biplot" types.
#' @param group_col A character string specifying where to find the group information.
#'   If the result was produced from a supported Glycoverse data container,
#'   sample information has already been added to the result.
#'   In this case, you can specify the column name in the sample information tibble
#'   to be used for coloring.
#' @param axes Integer vector selecting two distinct principal components.
#' @param label Use `TRUE` to label points, `FALSE` (default) for no labels,
#'   or a character vector to label only specific IDs. Other points remain
#'   visible. Crowded labels can be omitted by ggrepel.
#'   For 2 to 12 labels, long IDs may be numbered in the panel with a
#'   key in the caption. The original IDs are preserved in the data.
#' @param add_ellipse Whether to add group ellipses to individual and biplot scores.
#' @param point_size,alpha Point size and opacity for individual and biplot scores.
#' @param top_n Number of loading arrows to retain in variables and biplot views.
#'   `NULL` retains all arrows; a positive integer selects the largest squared
#'   loading norms. Biplots rescale arrows by a common display multiplier without
#'   changing scores or explained variance.
#' @inheritParams glyvis_plot_options
#'
#' @returns A `tidyplot` object, also inheriting from `ggplot`.
#' @export
plot_pca <- function(
  x,
  ...,
  type = "individual",
  groups = NULL,
  group_col = NULL,
  axes = c(1L, 2L),
  label = FALSE,
  add_ellipse = FALSE,
  point_size = 2,
  alpha = 0.8,
  top_n = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL,
  stats_args = list()
) {
  rlang::check_dots_empty()
  UseMethod("plot_pca")
}

#' @rdname plot_pca
#' @export
plot_pca.glystats_pca_res <- function(
  x,
  ...,
  type = "individual",
  groups = NULL,
  group_col = NULL,
  axes = c(1L, 2L),
  label = FALSE,
  add_ellipse = FALSE,
  point_size = 2,
  alpha = 0.8,
  top_n = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  .plot_pca(
    x,
    type = type,
    groups = groups,
    group_col = group_col,
    ...,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette,
    axes = axes,
    label = label,
    add_ellipse = add_ellipse,
    point_size = point_size,
    alpha = alpha,
    top_n = top_n
  )
}

#' @rdname plot_pca
#' @param stats_args A list of keyword arguments to pass to [glystats::gly_pca()].
#' @export
plot_pca.SummarizedExperiment <- function(
  x,
  ...,
  type = "individual",
  groups = NULL,
  group_col = NULL,
  stats_args = list(),
  axes = c(1L, 2L),
  label = FALSE,
  add_ellipse = FALSE,
  point_size = 2,
  alpha = 0.8,
  top_n = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  pca_res <- rlang::exec(glystats::gly_pca, x, !!!stats_args)
  .plot_pca(
    pca_res,
    type = type,
    groups = groups,
    group_col = group_col,
    ...,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette,
    axes = axes,
    label = label,
    add_ellipse = add_ellipse,
    point_size = point_size,
    alpha = alpha,
    top_n = top_n
  )
}

.plot_pca <- function(
  pca_res,
  type = "individual",
  groups = NULL,
  group_col = NULL,
  axes = c(1L, 2L),
  label = FALSE,
  top_n = NULL,
  add_ellipse = FALSE,
  ...,
  point_size = 2,
  alpha = 0.8
) {
  checkmate::assert_choice(
    type,
    c("screeplot", "individual", "variables", "biplot")
  )
  model <- pca_res$raw_result
  if (!inherits(model, "prcomp")) {
    cli::cli_abort("PCA plotting requires a prcomp result.")
  }
  .validate_group_args(groups, group_col)
  variance <- model$sdev^2 / sum(model$sdev^2) * 100
  if (type == "screeplot") {
    df <- data.frame(
      component = factor(
        paste0("PC", seq_along(variance)),
        levels = paste0("PC", seq_along(variance))
      ),
      variance = variance
    )
    return(
      .glyvis_barplot(df, "component", "variance", ...) +
        labs(x = "Principal component", y = "Variance explained (%)")
    )
  }
  checkmate::assert_integerish(
    axes,
    len = 2,
    lower = 1,
    upper = ncol(model$x),
    any.missing = FALSE
  )
  if (axes[1] == axes[2]) {
    cli::cli_abort("{.arg axes} must select two different components.")
  }
  samples <- data.frame(
    sample = rownames(model$x),
    x = model$x[, axes[1]],
    y = model$x[, axes[2]]
  )
  groups <- .prepare_groups(pca_res, groups, group_col)
  if (!is.null(groups)) {
    samples$group <- groups[samples$sample]
  }
  variables <- data.frame(
    variable = rownames(model$rotation),
    x = model$rotation[, axes[1]],
    y = model$rotation[, axes[2]]
  )
  if (type == "variables") {
    p <- .glyvis_loadings(
      variables,
      "x",
      "y",
      "variable",
      label = label,
      top_n = top_n,
      ...
    )
  } else {
    p <- .glyvis_scatter(
      samples,
      "x",
      "y",
      if (is.null(groups)) NULL else "group",
      label_col = "sample",
      label = if (type == "biplot") FALSE else label,
      add_ellipse = add_ellipse,
      point_size = point_size,
      alpha = alpha,
      ...
    )
    if (type == "biplot") {
      variables <- .glyvis_top(variables, variables$x^2 + variables$y^2, top_n)
      # One common multiplier preserves loading angles and relative lengths.
      extent <- max(sqrt(variables$x^2 + variables$y^2))
      multiplier <- if (extent > 0) {
        0.75 * max(sqrt(samples$x^2 + samples$y^2)) / extent
      } else {
        1
      }
      variables$x <- variables$x * multiplier
      variables$y <- variables$y * multiplier
      p <- p +
        .glyvis_arrows(
          variables,
          "x",
          "y",
          inherit.aes = FALSE,
          colour = .glyvis_muted
        )
      # Repel sample and variable labels together so they avoid each other.
      p <- p + labs(caption = sprintf("Loadings scaled by %.3g.", multiplier))
      p <- .glyvis_labels(
        p,
        rbind(
          .glyvis_label_data(samples, "x", "y", "sample"),
          .glyvis_label_data(variables, "x", "y", "variable")
        ),
        label,
        arrows = TRUE
      )
    }
  }
  p +
    labs(
      x = sprintf("PC%d (%.1f%%)", axes[1], variance[axes[1]]),
      y = sprintf("PC%d (%.1f%%)", axes[2], variance[axes[2]])
    ) +
    .glyvis_equal(p)
}

#' ROC plot
#'
#' Draw ROC curves.
#' Only two groups are allowed.
#' At most 10 variables can be plotted as curves.
#' Currently supported data types:
#' - `glystats_roc_res`: Result from [glystats::gly_roc()].
#' - `SummarizedExperiment`: A [glyexp::GlycomicSE()],
#'   [glyexp::GlycoproteomicSE()], or other compatible container.
#'   ROC analysis is first performed using [glystats::gly_roc()],
#'   then the result is plotted.
#'
#' @param x An object to be plotted.
#' @param type The type of plot, one of "dotplot" or "roc". Default is "roc".
#' @param auc_cutoff The AUC cutoff. Default is 0.5.
#' @param show_auc Include the supplied area under the curve in each curve's
#'   legend label. Defaults to `TRUE`.
#' @param show_ci Draw 95% confidence intervals on dot plots where both
#'   `auc_ci_low` and `auc_ci_high` are available. `NULL` draws intervals
#'   when there is at least 3 mm per variable. `TRUE` always draws supplied
#'   intervals and `FALSE` hides them. All estimates remain visible.
#' @param top_n Number of variables to retain when `type = "dotplot"`. `NULL`
#'   retains all variables; a positive integer selects the largest AUC values.
#'   Does not affect ROC curves.
#' @inheritParams glyvis_plot_options
#'
#' @returns A `tidyplot` object, also inheriting from `ggplot`.
#' @export
plot_roc <- function(
  x,
  ...,
  type = "roc",
  auc_cutoff = 0.5,
  top_n = NULL,
  show_auc = TRUE,
  show_ci = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL,
  stats_args = list()
) {
  rlang::check_dots_empty()
  UseMethod("plot_roc")
}

#' @rdname plot_roc
#' @export
plot_roc.glystats_roc_res <- function(
  x,
  ...,
  type = "roc",
  auc_cutoff = 0.5,
  top_n = NULL,
  show_auc = TRUE,
  show_ci = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  .plot_roc(
    x,
    type = type,
    auc_cutoff = auc_cutoff,
    ...,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette,
    top_n = top_n,
    show_auc = show_auc,
    show_ci = show_ci
  )
}

#' @rdname plot_roc
#' @param stats_args A list of keyword arguments to pass to [glystats::gly_roc()].
#' @export
plot_roc.SummarizedExperiment <- function(
  x,
  ...,
  type = "roc",
  auc_cutoff = 0.5,
  stats_args = list(),
  top_n = NULL,
  show_auc = TRUE,
  show_ci = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  checkmate::assert_choice(type, c("dotplot", "roc"))
  checkmate::assert_number(auc_cutoff, lower = 0, upper = 1)
  if (type == "roc" && nrow(x) > 10) {
    cli::cli_abort(c(
      "Number of variables must be less than or equal to 10.",
      "x" = "Current number of variables: {.val {nrow(x)}}",
      "i" = "Try to filter the experiment before plotting."
    ))
  }
  roc_res <- rlang::exec(glystats::gly_roc, x, !!!stats_args)
  .plot_roc(
    roc_res,
    type = type,
    auc_cutoff = auc_cutoff,
    ...,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette,
    top_n = top_n,
    show_auc = show_auc,
    show_ci = show_ci
  )
}

#' Internal function to plot ROC plot
#' @param roc_res A `glystats_roc_res` object.
#' @param type The type of plot, one of "dotplot" or "roc".
#' @param auc_cutoff The AUC cutoff.
#' @inheritParams glyvis_plot_options
#' @noRd
.plot_roc <- function(
  roc_res,
  type,
  auc_cutoff,
  ...,
  top_n = NULL,
  show_auc = TRUE,
  show_ci = NULL
) {
  checkmate::assert_flag(show_auc)
  checkmate::assert_flag(show_ci, null.ok = TRUE)
  checkmate::assert_choice(type, c("dotplot", "roc"))
  checkmate::assert_number(auc_cutoff, lower = 0, upper = 1)
  switch(
    type,
    dotplot = .plot_roc_dotplot(
      roc_res,
      auc_cutoff,
      ...,
      top_n = top_n,
      show_ci = show_ci
    ),
    roc = .plot_roc_curves(roc_res, ..., show_auc = show_auc)
  )
}

#' Internal function to plot ROC dotplot
#' @param roc_res A `glystats_roc_res` object.
#' @param auc_cutoff The AUC cutoff.
#' @inheritParams glyvis_plot_options
#' @noRd
.plot_roc_dotplot <- function(roc_res, auc_cutoff, ...) {
  df <- roc_res$tidy_result$auc %>%
    dplyr::mutate(
      candidate = .data$auc >= auc_cutoff
    )
  .glyvis_dotchart(
    df,
    x = .result_id_column(roc_res, "variable"),
    y = "auc",
    cutoff = auc_cutoff,
    ...
  ) +
    labs(y = "ROC AUC")
}

#' Internal function to plot ROC curves
#' @param roc_res A `glystats_roc_res` object.
#' @inheritParams glyvis_plot_options
#' @noRd
.plot_roc_curves <- function(
  roc_res,
  ...,
  show_auc = TRUE,
  width = NULL,
  height = NULL
) {
  if (nrow(roc_res$tidy_result$auc) > 10) {
    cli::cli_abort(c(
      "Number of variables must be less than or equal to 10 when {.arg type} is {.val roc}.",
      "x" = "Current number of variables: {.val {nrow(roc_res$tidy_result$auc)}}",
      "i" = "Use {.arg type} = {.val dotplot}."
    ))
  }
  id <- .result_id_column(roc_res, "variable")
  df <- roc_res$tidy_result$coords
  auc <- roc_res$tidy_result$auc
  df$false_positive_rate <- 1 - df$specificity
  beside <- nrow(auc) > 5L
  if (is.null(width)) {
    width <- if (beside) 75 else 66
  }
  if (is.null(height)) {
    height <- width
  }
  p <- .glyvis_plot(
    df,
    "false_positive_rate",
    "sensitivity",
    id,
    width = width,
    height = height,
    ...
  )
  labels <- as.character(auc[[id]])
  if (show_auc) {
    ok <- is.finite(auc$auc)
    values <- sprintf("(AUC %.3f)", auc$auc[ok])
    # Keep the AUC and its number together under long glycan identifiers.
    space <- if (is.na(width)) 65 else width
    available <- max(
      8,
      floor((space - 6) / (p$theme$legend.text$size / .pt * 0.57))
    )
    split <- nchar(labels[ok]) + nchar(values) + 2 > available
    labels[ok] <- paste0(labels[ok], if (any(split)) "\n" else "  ", values)
  }
  names(labels) <- auc[[id]]
  p <- .glyvis_legend(p, df[[id]], key_width = 9, labels = labels)
  # Keep all vertices in input order, including repeated false positive rates.
  for (axis in c("x", "y")) {
    scale <- p$scales$get_scales(axis)
    scale$breaks <- seq(0, 1, by = 0.25)
    scale$limits <- c(0, 1)
    scale$expand <- expansion(mult = 0.025)
  }
  p +
    geom_path(
      aes(linetype = .data[[id]]),
      linewidth = 0.55,
      linejoin = "round"
    ) +
    scale_linetype_manual(
      name = NULL,
      values = c(
        "solid",
        "52",
        "22",
        "6212",
        "13",
        "82",
        "4212",
        "3313",
        "7131",
        "42"
      ),
      labels = p$scales$get_scales("colour")$labels
    ) +
    annotate(
      "segment",
      x = 0,
      y = 0,
      xend = 1,
      yend = 1,
      linetype = "42",
      colour = "#788796",
      linewidth = 0.27
    ) +
    .glyvis_equal(p) +
    labs(x = "1 - specificity", y = "Sensitivity") +
    theme(
      legend.position = if (beside) "right" else "bottom",
      legend.key.width = unit(9, "mm"),
      legend.key.spacing.y = unit(1, "mm"),
      panel.grid.major = .glyvis_grid()
    )
}

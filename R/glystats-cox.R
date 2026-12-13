#' Plots for Cox Proportional Hazards Model
#'
#' Visualization for results from [glystats::gly_cox()] (`glystats_cox_res` objects).
#' Draw a dotchart for p-values.
#'
#' @param object A `glystats_cox_res` object.
#' @param p_cutoff The p-value cutoff. Defaults to 0.05.
#' @param p_col The column name for p-value. Defaults to "p_adj".
#'   Can also be "p_val" (raw p-values without multiple testing correction).
#' @inheritParams autoplot.glystats_anova_res
#' @inheritParams glyvis_plot_options
#'
#' @returns A `tidyplot` object, also inheriting from `ggplot`.
#' @export
autoplot.glystats_cox_res <- function(
  object,
  ...,
  p_cutoff = 0.05,
  p_col = "p_adj",
  top_n = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  .glyvis_p_chart(
    object$tidy_result,
    .result_id_column(object, "variable"),
    p_cutoff,
    p_col,
    ...,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette,
    top_n = top_n
  )
}

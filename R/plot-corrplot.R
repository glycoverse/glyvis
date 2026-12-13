#' Correlation Plot
#'
#' Draw a correlation matrix heatmap.
#' Currently supported data types:
#' - `glystats_cor_res`: Result from [glystats::gly_cor()].
#' - `SummarizedExperiment`: A [glyexp::GlycomicSE()],
#'   [glyexp::GlycoproteomicSE()], or other compatible container.
#'   Correlation analysis is first performed using [glystats::gly_cor()],
#'   then the result is plotted.
#'
#' @param x An object to be plotted.
#' @param label Whether to display correlation coefficients in cells.
#' @param digits Number of decimal places for coefficient labels.
#' @param triangle Part of the matrix to display: `"lower"` (default), `"upper"`,
#'   or `"full"`. Colors always span -1 to 1.
#' @param show_names Show row and column IDs. `NULL` displays names for up
#'   to 40 variables. Only tick labels are hidden on larger matrices.
#' @inheritParams plot_heatmap
#' @inheritParams glyvis_plot_options
#'
#' @returns A `tidyplot` object, also inheriting from `ggplot`.
#' @export
plot_corrplot <- function(
  x,
  ...,
  label = FALSE,
  digits = 2,
  triangle = "lower",
  show_names = NULL,
  na_col = "#C2C9CF",
  raster = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL,
  stats_args = list()
) {
  rlang::check_dots_empty()
  UseMethod("plot_corrplot")
}

#' @rdname plot_corrplot
#' @export
plot_corrplot.glystats_cor_res <- function(
  x,
  ...,
  label = FALSE,
  digits = 2,
  triangle = "lower",
  show_names = NULL,
  na_col = "#C2C9CF",
  raster = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  .plot_corrplot(
    x,
    ...,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette,
    label = label,
    digits = digits,
    triangle = triangle,
    show_names = show_names,
    na_col = na_col,
    raster = raster
  )
}

#' @rdname plot_corrplot
#' @param stats_args A list of keyword arguments to pass to [glystats::gly_cor()].
#' @export
plot_corrplot.SummarizedExperiment <- function(
  x,
  ...,
  stats_args = list(),
  label = FALSE,
  digits = 2,
  triangle = "lower",
  show_names = NULL,
  na_col = "#C2C9CF",
  raster = NULL,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  cor_res <- rlang::exec(glystats::gly_cor, x, !!!stats_args)
  .plot_corrplot(
    cor_res,
    ...,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette,
    label = label,
    digits = digits,
    triangle = triangle,
    show_names = show_names,
    na_col = na_col,
    raster = raster
  )
}

#' Internal function to plot correlation matrix
#' @param cor_res A `glystats_cor_res` object.
#' @inheritParams glyvis_plot_options
#' @noRd
.plot_corrplot <- function(
  cor_res,
  label = FALSE,
  digits = 2,
  triangle = "lower",
  show_names = NULL,
  na_col = "#C2C9CF",
  raster = NULL,
  palette = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  ...
) {
  if (is.null(palette)) {
    palette <- glyvis_palette(type = "diverging")
  }
  checkmate::assert_choice(triangle, c("lower", "upper", "full"))
  checkmate::assert_flag(label)
  checkmate::assert_flag(show_names, null.ok = TRUE)
  checkmate::assert_count(digits)
  checkmate::assert_number(fontsize, lower = 1, finite = TRUE)
  r <- cor_res$raw_result$r
  n <- nrow(r)
  ids <- colnames(r)
  if (is.null(ids)) {
    ids <- as.character(seq_len(n))
  }
  index <- which(
    switch(
      triangle,
      lower = lower.tri(r),
      upper = upper.tri(r),
      full = matrix(TRUE, n, n)
    ),
    arr.ind = TRUE
  )
  if (!nrow(index)) {
    cli::cli_abort(
      "At least two variables are required for a triangular correlation plot."
    )
  }
  df <- data.frame(
    x = factor(ids[index[, 2]], levels = ids),
    y = factor(ids[index[, 1]], levels = rev(ids)),
    coefficient = r[index]
  )
  if (is.null(show_names)) {
    show_names <- n <= 40L
  }
  cells <- if (triangle == "full") n else n - 1L
  # Reserve space for the sign, leading zero and decimal point as well as
  # significant digits. Use a square layout when neither side is specified.
  label_pt <- fontsize * 0.83
  text_width <- (digits + if (digits) 3 else 2) * 0.56
  side <- max(
    50,
    if (show_names) cells * fontsize / .pt * 1.15,
    if (label) cells * (text_width * label_pt / .pt + 1)
  )
  if (is.null(width)) {
    width <- if (is.null(height)) side else height
  }
  if (is.null(height)) {
    height <- width
  }
  p <- .glyvis_matrix(
    df,
    "x",
    "y",
    "coefficient",
    palette,
    c(-1, 1),
    na_col,
    show_names,
    show_names,
    raster,
    upper = triangle == "upper",
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    ...
  ) +
    labs(fill = "Correlation") +
    coord_fixed(expand = FALSE)
  if (label) {
    room <- min(c(width, height, side), na.rm = TRUE) / cells
    size <- min(label_pt, (room - 0.5) * .pt / text_width)
    if (size < 5) {
      cli::cli_warn(
        "Cell labels may overlap. Increase {.arg width} and {.arg height} or reduce {.arg digits}."
      )
    }
    df$text <- formatC(
      round(df$coefficient, digits) + 0,
      format = "f",
      digits = digits
    )
    df$text[is.na(df$coefficient)] <- ""
    p <- p +
      geom_text(
        data = df,
        aes(
          label = .data$text,
          colour = after_scale(.glyvis_text_colour(.data$fill))
        ),
        size = max(5.5, size) / .pt,
        family = family,
        show.legend = FALSE
      )
  }
  p
}

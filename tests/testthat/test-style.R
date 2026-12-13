test_that("the shared style preserves sizing and leaves other plots untouched", {
  old_theme <- ggplot2::theme_get()
  old_options <- options()
  p <- .glyvis_plot(
    data.frame(x = 1:3, y = 3:1),
    "x",
    "y",
    title = "Example",
    width = 70,
    height = 44,
    fontsize = 10,
    family = "serif"
  ) +
    ggplot2::geom_point()
  expect_s3_class(p, "tidyplot")
  expect_s3_class(theme_glyvis(), "theme")
  expect_equal(p$theme$text$family, "serif")
  expect_equal(p$theme$axis.title$size, 10)
  expect_lt(p$theme$axis.text$size, p$theme$axis.title$size)
  expect_gt(p$theme$plot.title$size, p$theme$axis.title$size)
  expect_equal(as.numeric(p$theme$panel.widths), rep(70, 2))
  expect_equal(as.numeric(p$theme$panel.heights), rep(44, 2))
  expect_equal(unique(ggplot2::layer_data(p)$colour), glyvis_palette(1))
  expect_identical(ggplot2::theme_get(), old_theme)
  expect_identical(
    options()[grep("^tidyplots", names(options()))],
    old_options[grep("^tidyplots", names(old_options))]
  )
})

test_that("discrete colours are stable across subsets, including empty levels", {
  expect_identical(glyvis_palette(3), glyvis_palette(15)[1:3])
  expect_identical(glyvis_palette(12), glyvis_palette(15)[1:12])
  expect_length(unique(glyvis_palette(15)), 15)
  for (type in c("sequential", "diverging")) {
    expect_length(glyvis_palette(7, type), 7)
    expect_length(unique(glyvis_palette(7, type)), 7)
  }
  expect_error(glyvis_palette(0), "n")
  df <- data.frame(x = 1:3, y = 1:3, group = factor(c("C", "A", "B")))
  get_colours <- function(data, ...) {
    p <- .glyvis_plot(data, "x", "y", "group", ...) + ggplot2::geom_point()
    ggplot2::layer_data(p)$colour
  }
  expect_equal(get_colours(df[1:2, ]), get_colours(df)[1:2])
  expect_equal(
    get_colours(df[1:2, ], palette = c(C = "red", A = "blue")),
    c("red", "blue")
  )
})

test_that("legends wrap identifiers without changing data or splitting short tokens", {
  ids <- c("Hex(5)HexNAc(4)NeuAc(2)", "Hex(6)HexNAc(3)")
  p <- .glyvis_plot(
    data.frame(x = 1:2, y = 2:1, id = ids),
    "x",
    "y",
    "id",
    width = 35
  ) +
    ggplot2::geom_point()
  scale <- ggplot2::ggplot_build(p)$plot$scales$get_scales("colour")
  expect_identical(p$data$id, ids)
  expect_true(any(grepl("\n", scale$get_labels())))
  expect_equal(gsub("\n", "", scale$get_labels()), ids)
  expect_equal(
    .glyvis_wrap(c("Hex(5)HexNAc(4)", NA), 10),
    c("Hex(5)\nHexNAc(4)", NA)
  )
  expect_equal(.glyvis_wrap("ABC", 1), "A\nB\nC")
  expect_equal(.glyvis_wrap("Hex(5)HexNAc(4)", 14), "Hex(5)\nHexNAc(4)")
})

test_that("long plot titles are fitted without changing short or math titles", {
  withr::local_pdf(file = tempfile(fileext = ".pdf"))
  long <- "Principal component analysis of samples with unusually lengthy group identifiers"
  df <- data.frame(x = 1:3, y = 3:1)
  p <- .glyvis_plot(df, "x", "y", title = long, width = 50)
  expect_equal(gsub("\n", " ", p$labels$title), long)
  expect_lte(
    .glyvis_text_mm(p$labels$title, 10.8, "sans", "bold")["width", 1],
    50
  )
  wider <- .glyvis_plot(
    df,
    "x",
    "y",
    title = long,
    width = 50,
    title_width = 100
  )
  expect_lt(
    length(strsplit(wider$labels$title, "\n")[[1]]),
    length(strsplit(p$labels$title, "\n")[[1]])
  )
  math <- expression(log[2] ~ abundance)
  expect_identical(.glyvis_plot(df, "x", "y", title = math)$labels$title, math)
  expect_identical(
    .glyvis_fit_text("Line one\nLine two", 50, 10, "sans"),
    "Line one\nLine two"
  )
})

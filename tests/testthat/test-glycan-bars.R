test_that("number formatting preserves units and distinguishes tiny bars", {
  quantity <- .glyvis_quantity(c(0, 1, 291, 1000), "equal", "Count")
  expect_equal(quantity$text, c("0", "1", "291", "1,000"))
  expect_equal(quantity$ticks(c(-100, 0, 100)), c("100", "0", "100"))
  expect_true(all(quantity$breaks(c(0, 2)) %% 1 == 0))
  x <- c(0, 0.25, 25000, 1.764e8)
  quantity <- .glyvis_quantity(x, "abundance", "Abundance")
  expect_equal(quantity$text, c("0", "<0.001", "0.025", "176.4"))
  expect_equal(quantity$ticks(c(0, 1e8)), c("0", "100"))
  expect_match(deparse(quantity$title), "10\\^6")
})

test_that("distribution labels keep all bins and leave bar heights untouched", {
  withr::local_pdf(file = tempfile(fileext = ".pdf"))
  df <- data.frame(
    category = factor(c(as.character(1:7), ">=8")),
    value = c(0, 14, 2, 0, 1, 2, 3, 55)
  )
  draw <- function(data, ...) {
    .glyvis_count_bars(data, "equal", "Sites", "Count", ...)
  }
  p <- draw(df, label = TRUE)
  built <- ggplot2::ggplot_build(p)
  expect_equal(built$data[[1]]$ymax, df$value)
  expect_true(all(built$data[[2]]$y > df$value))
  expect_equal(built$data[[2]]$label, as.character(df$value))
  expect_null(p$theme$panel.grid.major.y)
  expect_s3_class(
    draw(df, label = FALSE)$theme$panel.grid.major.y,
    "element_line"
  )
  expect_equal(built$layout$panel_scales_x[[1]]$get_labels()[8], "8+")
  expect_equal(ggplot2::layer_data(draw(df, label = FALSE))$ymax, df$value)
  df$value[] <- 0
  p <- draw(df, label = TRUE)
  expect_equal(ggplot2::layer_data(p)$ymax, df$value)
  expect_s3_class(ggplot2::ggplotGrob(p), "gtable")
})

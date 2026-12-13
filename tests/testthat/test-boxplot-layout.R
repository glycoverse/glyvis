test_that("boxes and raw points keep the same values and facet order", {
  x <- toy_se()[c(3, 1, 2), ]
  rownames(x) <- c("V3", "V1", "V2")
  for (draw in list(plot_boxplot, function(x, ...) {
    ggplot2::autoplot(x, type = "boxplot", ...)
  })) {
    p <- draw(x, log_transform = FALSE)
    withr::local_seed(23)
    seed <- .Random.seed
    built <- ggplot2::ggplot_build(p)
    expect_identical(.Random.seed, seed)
    expect_identical(built$data, ggplot2::ggplot_build(p)$data)
    expect_equal(as.character(built$layout$layout$.variable), rownames(x))
    boxes <- built$data[[1]]
    points <- built$data[[2]]
    expect_equal(points$y, p$data$value)
    expect_equal(boxes$middle, c(7, 19, 5, 17, 6, 18))
    expect_true(all(points$x > round(points$x)))
    expect_true(all(boxes$xmax <= round(boxes$x) + 1e-8))
    overlay <- draw(x, point_position = "overlay", log_transform = FALSE)
    expect_equal(as.numeric(ggplot2::layer_data(overlay)$x), rep(1:2, 3))
    expect_equal(ggplot2::layer_data(overlay)$middle, boxes$middle)
    expect_equal(ggplot2::layer_data(overlay, 2)$y, p$data$value)
    expect_error(draw(x, point_position = "unsupported"), "point_position")
  }
})

test_that("numeric groups are categorical and points can be removed", {
  p <- plot_boxplot(toy_se(), group_col = "batch", points = FALSE)
  expect_length(p$layers, 1)
  boxes <- ggplot2::layer_data(p)
  expect_equal(nrow(boxes), 8)
  expect_equal(sort(unique(boxes$colour)), sort(glyvis_palette(2)))
  expect_equal(as.numeric(boxes$x), rep(1:2, 4))
  expect_equal(p$labels$x, "batch")
  expect_s3_class(ggplot2::ggplotGrob(p), "gtable")
})

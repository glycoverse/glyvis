test_that("tree rotation preserves reading order and tree heights", {
  skip_if_not_installed("ggdendro")
  tree <- stats::hclust(stats::dist(toy_matrix()))
  result <- structure(list(raw_result = tree), class = "glystats_hclust_res")
  for (rotate in c(TRUE, FALSE)) {
    p <- ggplot2::autoplot(result, rotate = rotate, palette = "red")
    built <- ggplot2::ggplot_build(p)
    layer <- built$data[[1]]
    expect_equal(unique(layer$colour), "red")
    expect_equal(range(layer$y, layer$yend), c(0, max(tree$height)))
    axis <- built$layout$panel_scales_x[[1]]
    expect_equal(axis$get_labels(), tree$labels[tree$order])
    expect_equal(sign(diff(axis$get_breaks())), rep(if (rotate) -1 else 1, 3))
    expect_s3_class(ggplot2::ggplotGrob(p), "gtable")
    hidden <- ggplot2::autoplot(result, rotate = rotate, labels = FALSE)
    expect_null(hidden$scales$get_scales("x")$breaks)
    expect_s3_class(ggplot2::ggplotGrob(hidden), "gtable")
  }
})

test_that("logos use labelled probability axes and stable amino acid colours", {
  skip_if_not_installed("ggseqlogo")
  x <- test_gp_se[1:4, ]
  SummarizedExperiment::rowData(x)$site_sequence <- c(
    "AANST",
    "TTNSS",
    "AANAT",
    "KGNES"
  )
  p <- plot_logo(x, logo_args = list(method = "probability"))
  short <- plot_logo(x, logo_args = list(method = "prob"), show_legend = FALSE)
  expect_equal(p$labels$y, "Probability")
  expect_equal(p$labels$y, short$labels$y)
  expect_equal(p$scales$get_scales("x")$labels, -2:2)
  expect_equal(short$theme$legend.position, "none")
  built <- ggplot2::ggplot_build(p)
  expect_length(built$plot$guides$guides, 1L)
  expect_equal(
    built$plot$scales$get_scales("fill")$map(c("Acidic", "Basic")),
    glyvis_palette(2)[2:1]
  )
  expect_equal(max(built$data[[1]]$y), 1, tolerance = 1e-6)
  expect_s3_class(ggplot2::ggplotGrob(p), "gtable")
  palette <- c(
    Acidic = "red",
    Basic = "navy",
    Hydrophobic = "black",
    Neutral = "purple",
    Polar = "green"
  )
  p <- plot_logo(x, palette = palette, logo_args = list(method = "prob"))
  expect_equal(
    ggplot2::ggplot_build(p)$plot$scales$get_scales("fill")$map(names(palette)),
    unname(palette)
  )
  p <- plot_logo(
    x,
    palette = palette,
    logo_args = list(method = "prob", col_scheme = "chemistry")
  )
  expect_false("navy" %in% ggplot2::layer_data(p)$fill)
})

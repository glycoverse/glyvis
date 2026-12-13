test_that("pie labels distinguish small shares and near totals from zero and one", {
  x <- c(0, 1e-10, .001, .5, .999, 1 - 1e-10, 1)
  expect_equal(
    .pie_percent(x, 1),
    c("0.0%", "<0.1%", "0.1%", "50.0%", "99.9%", ">99.9%", "100.0%")
  )
  expect_equal(
    .pie_percent(x, 0),
    c("0%", "<1%", "<1%", "50%", ">99%", ">99%", "100%")
  )
})

test_that("pies fit rectangular panels and keep category colours across layouts", {
  withr::local_pdf(file = tempfile(fileext = ".pdf"))
  input <- data.frame(
    category = factor(c("A", "B", "C", "D")),
    value = c(1, 2, 3, 4),
    proportion = c(.1, .2, .3, .4)
  )
  for (layout in c("radial", "key")) {
    p <- .n_pie(input, layout = layout, width = 92, height = 60, digits = 0)
    panel <- ggplot2::ggplot_build(p)$layout$panel_params[[1]]
    expect_equal(diff(panel$x.range) / diff(panel$y.range), 92 / 60)
    expect_null(p$scales$get_scales("x")$breaks)
    expect_null(p$scales$get_scales("y")$breaks)
    expect_equal(unique(ggplot2::layer_data(p, 1)$fill), glyvis_palette(4))
    labels <- p$layers[[3]]$data
    expect_equal(labels$percent, c("10%", "20%", "30%", "40%"))
    expect_true(all(labels$label_x - labels$box_width / 2 >= panel$x.range[1]))
    expect_true(all(labels$label_x + labels$box_width / 2 <= panel$x.range[2]))
    expect_true(all(labels$label_y - labels$box_height / 2 >= panel$y.range[1]))
    expect_true(all(labels$label_y + labels$box_height / 2 <= panel$y.range[2]))
    expect_s3_class(ggplot2::ggplotGrob(p), "gtable")
  }
  expect_s3_class(.n_pie(input)$layers[[2]]$geom, "GeomSegment")
  input$value <- c(1, 0, 4, 0)
  input$proportion <- input$value / sum(input$value)
  keyed <- .n_pie(input)
  expect_s3_class(keyed$layers[[2]]$geom, "GeomPoint")
  expect_equal(
    unique(ggplot2::layer_data(keyed, 1)$fill),
    glyvis_palette(4)[c(1, 3)]
  )
  expect_equal(ggplot2::layer_data(keyed, 2)$colour, glyvis_palette(4))
  expect_error(.n_pie(input, layout = "unknown"), "layout")
  expect_error(.n_pie(input, digits = -1), "digits")
})

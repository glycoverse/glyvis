test_that("sample strips follow filtering and column reordering", {
  mat <- toy_matrix()
  mat[, 3] <- 9
  mat[2, 5] <- NA_real_
  group <- c("B", "A", "C", "A", NA, "B")
  x <- SummarizedExperiment::SummarizedExperiment(
    assays = list(mat),
    colData = S4Vectors::DataFrame(condition = group)
  )
  names(group) <- colnames(mat)
  tree <- stats::hclust(stats::dist(t(mat[, -3])))
  palette <- c(A = "#007770", B = "#CC3300")
  for (draw in list(plot_heatmap, ggplot2::autoplot)) {
    expect_warning(
      p <- draw(
        x,
        cluster_cols = tree,
        cluster_rows = FALSE,
        annotation_col = "condition",
        annotation_palette = palette,
        raster = TRUE,
        na_col = "grey80"
      ),
      "S3"
    )
    expect_no_message(built <- ggplot2::ggplot_build(p))
    cells <- built$data[[1]]
    strip <- built$data[[2]]
    segments <- built$data[[3]]
    ids <- colnames(mat)[-3][tree$order]
    expected <- unname(palette[group[ids]])
    expected[is.na(expected)] <- "grey80"
    expect_s3_class(p$layers[[1]]$geom, "GeomRaster")
    expect_equal(levels(p$data$sample), ids)
    expect_equal(strip$fill, expected)
    expect_equal(as.numeric(strip$x), seq_along(ids))
    expect_gt(min(strip$ymin), max(cells$ymax))
    expect_gt(min(segments$y), max(strip$ymax))
    expect_equal(
      sort(segments$x[segments$y == min(segments$y)]),
      seq_along(ids)
    )
    expect_equal(cells$fill[is.na(p$data$value)], "grey80")
    expect_equal(p$labels$fill, "Z score")
    expect_equal(p$labels$colour, "condition")
    expect_s3_class(ggplot2::ggplotGrob(p), "gtable")
  }
  expect_error(plot_heatmap(x, annotation_col = "unknown"), "unknown")
})

test_that("heatmap scales, names and geometry work on small and large inputs", {
  x <- toy_se()
  p <- plot_heatmap(x, annotation_col = "batch")
  expect_length(unique(ggplot2::layer_data(p, 2)$fill), 2)
  expect_equal(p$scales$get_scales("y")$position, "right")
  plain <- plot_heatmap(x, cluster_rows = FALSE)
  expect_no_message(ggplot2::ggplotGrob(plain))
  expect_s3_class(plain$layers[[1]]$geom, "GeomTile")
  limits <- plain$scales$get_scales("fill")$limits
  expect_equal(limits[1], -limits[2])
  mat <- matrix(seq_len(101 * 100), 101, 100)
  x <- SummarizedExperiment::SummarizedExperiment(assays = list(mat))
  draw <- function(...) {
    plot_heatmap(x, cluster_rows = FALSE, cluster_cols = FALSE, ...)
  }
  expect_s3_class(draw()$layers[[1]]$geom, "GeomRaster")
  expect_s3_class(draw(raster = FALSE)$layers[[1]]$geom, "GeomTile")
  expect_error(draw(raster = 0), "raster")
})

test_that("matrix text contrasts with mapped colours, including replacement scales", {
  r <- matrix(c(1, -1, 0, -1, 1, NA, 0, NA, 1), 3)
  x <- structure(list(raw_result = list(r = r)), class = "glystats_cor_res")
  p <- ggplot2::autoplot(
    x,
    label = TRUE,
    triangle = "full",
    digits = 1,
    palette = c("black", "white", "black"),
    na_col = "grey80"
  )
  expect_no_message(layers <- ggplot2::ggplot_build(p)$data)
  expect_equal(p$scales$get_scales("fill")$limits, c(-1, 1))
  expect_equal(layers[[2]]$colour[1:3], c("white", "white", "#101820"))
  expect_equal(layers[[2]]$label[1:3], c("1.0", "-1.0", "0.0"))
  expect_true(all(layers[[2]]$label[is.na(r)] == ""))
  p <- suppressMessages(
    p +
      ggplot2::scale_fill_gradient(
        low = "white",
        high = "white",
        na.value = "white"
      )
  )
  expect_equal(unique(ggplot2::layer_data(p, 2)$colour), "#101820")
  p <- plot_corrplot(x, triangle = "upper", show_names = FALSE, raster = TRUE)
  expect_equal(p$scales$get_scales("x")$position, "top")
  expect_equal(p$data$coefficient, r[upper.tri(r)])
  expect_s3_class(p$theme$axis.text.y, "element_blank")
  expect_no_message(ggplot2::ggplotGrob(p))
})

test_that("the heatmap key and sample strip are visually distinct", {
  skip_on_ci()
  skip_on_cran()
  vdiffr::expect_doppelganger(
    "Clustered heatmap with sample groups",
    plot_heatmap(toy_se(), annotation_col = "group", show_rownames = TRUE)
  )
})

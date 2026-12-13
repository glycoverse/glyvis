test_that("embedding coordinates stay isotropic at fixed panel sizes", {
  df <- tibble::tibble(
    sample = letters[1:6],
    umap1 = 1:6,
    umap2 = (1:6)^2,
    group = rep(c("A", "B"), 3)
  )
  fit <- structure(list(tidy_result = df), class = "glystats_umap_res")
  for (size in list(c(50, 50), c(80, 40), c(50, 70))) {
    p <- plot_umap(fit, width = size[1], height = size[2])
    build <- ggplot2::ggplot_build(p)
    pp <- build$layout$panel_params[[1]]
    expect_equal(diff(pp$x.range) / size[1], diff(pp$y.range) / size[2])
    expect_equal(build$data[[1]]$x, df$umap1)
    expect_equal(build$data[[1]]$y, df$umap2)
    expect_length(unique(build$data[[1]]$shape), 2)
    expect_equal(p$labels$x, "UMAP 1")
    expect_equal(p$labels$y, "UMAP 2")
  }
  expect_s3_class(
    ggplot2::ggplotGrob(plot_umap(fit, width = NA, height = NA)),
    "gtable"
  )
})

test_that("labels can select identifiers without filtering observations", {
  df <- tibble::tibble(
    sample = letters[1:8],
    tsne1 = 1:8,
    tsne2 = c(2:8, 2),
    group = rep(c("Control", "Case"), 4)
  )
  fit <- structure(list(tidy_result = df), class = "glystats_tsne_res")
  p <- autoplot(fit, label = c("d", "g"), family = "serif", fontsize = 11)
  built <- ggplot2::ggplot_build(p)$data
  expect_equal(nrow(built[[1]]), 8L)
  expect_equal(built[[2]]$label, c("", "", "", "d", "", "", "g", ""))
  expect_equal(unique(built[[2]]$family), "serif")
  expect_equal(unique(built[[2]]$size), p$theme$axis.text$size / ggplot2::.pt)
  expect_error(plot_tsne(fit, label = "missing"), "label")
  expect_equal(
    unique(
      ggplot2::layer_data(plot_tsne(
        fit,
        groups = setNames(letters[1:8], letters[1:8])
      ))$shape
    ),
    21
  )
  expect_error(plot_tsne(fit, alpha = 1.5), "alpha")
  expect_error(plot_tsne(fit, point_size = -1), "point_size")
})

test_that("biplot annotations for both datasets share one repulsion layer", {
  x <- matrix(
    c(1, 3, 8, 3, 2, 5, 2, 4, 9, 4, 6, 7),
    nrow = 4,
    dimnames = list(paste0("S", 1:4), paste0("V", 1:3))
  )
  model <- stats::prcomp(x)
  fit <- structure(
    list(
      raw_result = model,
      tidy_result = list(samples = tibble::tibble(sample = rownames(x)))
    ),
    class = "glystats_pca_res"
  )
  p <- plot_pca(fit, type = "biplot", label = c("V1", "S2"))
  data <- ggplot2::ggplot_build(p)$data
  expect_length(data, 3)
  expect_setequal(data[[3]]$label, c("", "V1", "S2"))
  expect_equal(data[[3]]$x, c(data[[1]]$x, data[[2]]$xend))
  expect_equal(data[[3]]$y, c(data[[1]]$y, data[[2]]$yend))
  expect_match(p$labels$caption, "scaled")
  p <- plot_pca(fit, type = "variables", palette = "purple")
  expect_equal(unique(ggplot2::layer_data(p)$colour), "purple")
})

test_that("missing sample groups use a visible symbol on white", {
  df <- data.frame(
    x = 1:3,
    y = 3:1,
    group = factor(c("A", NA, "B")),
    id = letters[1:3]
  )
  p <- .glyvis_scatter(df, "x", "y", "group", "id")
  built <- ggplot2::ggplot_build(p)
  expect_equal(built$data[[1]]$shape[2], 4)
  expect_equal(built$data[[1]]$colour[2], .glyvis_muted)
  expect_true(
    "Missing" %in% built$plot$scales$get_scales("colour")$get_labels()
  )
  expect_no_warning(ggplot2::ggplotGrob(p))
})

test_that("unassigned samples keep the cross even with many groups", {
  df <- data.frame(
    x = 1:7,
    y = 7:1,
    id = letters[1:7],
    group = factor(c(LETTERS[1:6], NA))
  )
  p <- .glyvis_scatter(df, "x", "y", "group", "id")
  expect_equal(ggplot2::layer_data(p)$shape, c(rep(21, 6), 4))
  expect_no_warning(ggplot2::ggplotGrob(p))
})

test_that("long loading names use a numbered key and retain the biplot multiplier", {
  withr::local_pdf(file = tempfile(fileext = ".pdf"))
  ids <- c(
    "Hex(5)HexNAc(4)NeuAc(2)",
    "Hex(4)HexNAc(3)dHex(1)",
    "Hex(5)HexNAc(3)"
  )
  x <- matrix(
    c(1, 3, 8, 3, 2, 5, 2, 4, 9, 4, 6, 7),
    nrow = 4,
    dimnames = list(paste0("S", 1:4), ids)
  )
  fit <- structure(
    list(
      raw_result = stats::prcomp(x),
      tidy_result = list(samples = tibble::tibble(sample = rownames(x)))
    ),
    class = "glystats_pca_res"
  )
  for (type in c("variables", "biplot")) {
    p <- plot_pca(fit, type = type, label = ids)
    built <- ggplot2::ggplot_build(p)$data
    expect_equal(tail(built[[length(built)]]$label, 3), as.character(1:3))
    for (id in ids) {
      expect_match(p$labels$caption, id, fixed = TRUE)
    }
    if (type == "biplot") {
      expect_match(p$labels$caption, "Loadings scaled")
    }
    arrows <- built[[length(built) - 1]]
    expect_equal(
      arrows$xend / arrows$yend,
      unname(fit$raw_result$rotation[, 1] / fit$raw_result$rotation[, 2])
    )
    expect_no_warning(ggplot2::ggplotGrob(p))
  }
})

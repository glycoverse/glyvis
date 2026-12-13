test_that("dense rank ticks do not discard tests and top_n restores IDs", {
  tab <- tibble::tibble(
    variable = paste0("marker ", 1:220),
    p_adj = (220:1) / 220
  )
  fit <- structure(list(tidy_result = tab), class = "glystats_cox_res")
  p <- autoplot(fit)
  expect_equal(p$labels$x, "Variable rank")
  b <- ggplot2::ggplot_build(p)
  axis <- b$layout$panel_params[[1]]$y
  expect_lt(length(axis$get_labels()), 15)
  expect_true("1" %in% axis$get_labels())
  expect_equal(nrow(b$data[[2]]), nrow(tab))
  expect_equal(b$data[[2]]$y, -log10(tab$p_adj))
  selected <- autoplot(fit, top_n = 5)
  expect_setequal(as.character(selected$data$variable), tail(tab$variable, 5))
  expect_setequal(
    ggplot2::ggplot_build(selected)$layout$panel_params[[1]]$y$get_labels(),
    tail(tab$variable, 5)
  )
  p0 <- autoplot(fit, p_cutoff = 0)
  expect_length(p0$layers, 1)
  expect_no_warning(ggplot2::ggplotGrob(p0))
})

test_that("ROC intervals use supplied bounds and remain matched after ranking", {
  tbl <- tibble::tibble(
    variable = c("A", "B", "C"),
    auc = c(.5, .8, .6),
    auc_ci_low = c(.3, .7, NA),
    auc_ci_high = c(.7, .9, NA)
  )
  coords <- tibble::tibble(
    variable = rep(rev(tbl$variable), each = 3),
    specificity = rep(c(1, .5, 0), 3),
    sensitivity = c(0, .6, 1, 0, .8, 1, 0, .5, 1)
  )
  fit <- structure(
    list(tidy_result = list(auc = tbl, coords = coords)),
    class = "glystats_roc_res"
  )
  for (draw in list(plot_roc, autoplot)) {
    p <- draw(fit, type = "dotplot", top_n = 2)
    b <- ggplot2::ggplot_build(p)$data
    expect_equal(b[[2]]$ymin, .7)
    expect_equal(b[[2]]$ymax, .9)
    expect_equal(b[[3]]$y, c(.8, .6))
    expect_match(p$labels$caption, "95%")
    expect_null(draw(fit, type = "dotplot", show_ci = FALSE)$labels$caption)
    p <- draw(fit, type = "roc")
    built <- ggplot2::ggplot_build(p)
    expect_equal(
      built$plot$scales$get_scales("colour")$get_labels(),
      c("A  (AUC 0.500)", "B  (AUC 0.800)", "C  (AUC 0.600)")
    )
    expect_length(unique(built$data[[1]]$linetype), 3)
    p <- draw(fit, type = "roc", show_auc = FALSE)
    expect_equal(
      ggplot2::ggplot_build(p)$plot$scales$get_scales("colour")$get_labels(),
      tbl$variable
    )
  }
})

test_that("signed plots use symmetric limits and distinguish unavailable fold changes", {
  tab <- tibble::tibble(
    variable = letters[1:5],
    log2fc = c(-3, 0, 1, 2, NA),
    p_adj = c(.001, .01, .1, 0, .9)
  )
  fit <- structure(list(tidy_result = tab), class = "glystats_ttest_res")
  p <- plot_volcano(fit)
  b <- ggplot2::ggplot_build(p)
  expect_equal(sum(b$layout$panel_params[[1]]$x.range), 0)
  expect_equal(b$data[[1]]$y, c(3, 2, 1, 4, -log10(.9)))
  expect_equal(p$data$p_adj, tab$p_adj)
  expect_equal(
    b$plot$scales$get_scales("colour")$get_labels(),
    c("Down (1)", "Other (2)", "Up (1)")
  )
  expect_match(p$labels$caption, "Reported P = 0 shown at 4", fixed = TRUE)
  expect_error(plot_volcano(fit, p_cutoff = 2), "p_cutoff")
  expect_no_warning(ggplot2::ggplot_build(plot_volcano(
    fit,
    p_cutoff = 0,
    log2fc_cutoff = 0
  )))
})

test_that("component plots retain model order with no summarization", {
  df <- data.frame(component = c("p1", "o1"), prop_var_explained = c(.4, .22))
  p <- .plot_oplsda_variance(list(tidy_result = list(variance = df)))
  b <- ggplot2::ggplot_build(p)
  expect_equal(b$data[[1]]$y, df$prop_var_explained)
  expect_equal(b$layout$panel_params[[1]]$x$get_labels(), df$component)
  expect_true(any(grepl("%", b$layout$panel_params[[1]]$y$get_labels())))
})

test_that("dense AUC plots show all estimates and allow explicit interval control", {
  auc <- seq(0.1, 0.9, length.out = 80)
  tab <- data.frame(
    variable = paste0("v", seq_along(auc)),
    auc = auc,
    auc_ci_low = auc - .1,
    auc_ci_high = auc + .1
  )
  fit <- structure(
    list(tidy_result = list(auc = tab)),
    class = "glystats_roc_res"
  )
  for (draw in list(plot_roc, ggplot2::autoplot)) {
    p <- draw(fit, type = "dotplot")
    expect_null(p$labels$caption)
    expect_no_warning(built <- ggplot2::ggplot_build(p))
    expect_length(built$data, 2)
    expect_equal(built$data[[2]]$y, auc)
    ci <- draw(fit, type = "dotplot", show_ci = TRUE)
    expect_equal(ggplot2::layer_data(ci, 2)$ymin, tab$auc_ci_low)
    roomy <- draw(fit, type = "dotplot", height = 240)
    expect_equal(ggplot2::layer_data(roomy, 2)$ymax, tab$auc_ci_high)
  }
})

test_that("volcano labels can use the space between fold-change thresholds", {
  withr::local_pdf(file = tempfile(fileext = ".pdf"))
  ids <- c("Hex(6)HexNAc(5)dHex(1)NeuAc(3)", "Hex(3)HexNAc(4)dHex(1)", "G")
  tbl <- data.frame(
    variable = ids,
    log2fc = c(1.25, -1, .1),
    p_adj = c(1e-8, 1e-6, .4)
  )
  fit <- structure(list(tidy_result = tbl), class = "glystats_ttest_res")
  p <- plot_volcano(
    fit,
    label = ids[1:2],
    log2fc_cutoff = 0.5,
    width = 90,
    height = 70
  )
  layers <- ggplot2::ggplot_build(p)$data
  expect_equal(layers[[1]]$x, tbl$log2fc)
  expect_equal(layers[[2]]$xintercept, c(-.5, .5))
  expect_equal(layers[[4]]$x, c(0, 0, .1))
  expect_true(grepl("\n", layers[[4]]$label[1]))
  expect_equal(gsub("\n", "", layers[[4]]$label), c(ids[1:2], ""))
  expect_equal(p$data$variable, ids)
  # A point in the middle or no room between the guides needs local labels.
  for (q in list(
    plot_volcano(fit, label = ids),
    plot_volcano(fit, label = ids[1:2], log2fc_cutoff = 0)
  )) {
    expect_no_warning(ggplot2::ggplotGrob(q))
    expect_equal(ggplot2::layer_data(q, 4)$x, tbl$log2fc)
  }
})

test_that("an identifier key can share a volcano caption with a zero P note", {
  withr::local_pdf(file = tempfile(fileext = ".pdf"))
  ids <- c("Hex(5)HexNAc(4)NeuAc(2)", "Hex(4)HexNAc(3)dHex(2)")
  tbl <- data.frame(variable = ids, log2fc = c(-2, 2), p_adj = c(0, .1))
  fit <- structure(list(tidy_result = tbl), class = "glystats_ttest_res")
  p <- plot_volcano(fit, label = TRUE)
  expect_match(p$labels$caption, "Reported P = 0", fixed = TRUE)
  for (id in ids) {
    expect_match(p$labels$caption, id, fixed = TRUE)
  }
  expect_equal(ggplot2::layer_data(p, 4)$label, c("1", "2"))
})

test_that("volcano leaders and full identifiers clear the guides", {
  skip_on_ci()
  skip_on_cran()
  withr::local_pdf(file = tempfile(fileext = ".pdf"))
  tab <- tibble::tibble(
    variable = c(
      "Hex(6)HexNAc(5)dHex(1)NeuAc(3)",
      "Hex(3)HexNAc(4)dHex(1)",
      letters[1:6]
    ),
    log2fc = c(1.2, -1.1, -.65, -.42, -.12, .13, .45, .76),
    p_adj = 10^-c(8, 6, 2, .78, .25, .5, 1, 2.8)
  )
  fit <- structure(list(tidy_result = tab), class = "glystats_ttest_res")
  vdiffr::expect_doppelganger(
    "Selected volcano labels",
    plot_volcano(
      fit,
      log2fc_cutoff = 0.5,
      label = tab$variable[1:2],
      width = 90,
      height = 70
    )
  )
})

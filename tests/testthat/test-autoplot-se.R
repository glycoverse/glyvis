skip_on_ci()
skip_on_cran()

test_that("autoplot for SummarizedExperiment", {
  x <- toy_se()

  vdiffr::expect_doppelganger(
    "autoplot.summarized_experiment.boxplot",
    autoplot(x, type = "boxplot")
  )

  vdiffr::expect_doppelganger(
    "autoplot.summarized_experiment.heatmap",
    autoplot(x, type = "heatmap")
  )
})

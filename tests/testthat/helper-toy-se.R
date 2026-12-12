toy_matrix <- function() {
  matrix(
    1:24,
    nrow = 4,
    dimnames = list(paste0("V", 1:4), paste0("S", 1:6))
  )
}

toy_se <- function() {
  SummarizedExperiment::SummarizedExperiment(
    assays = list(abundance = toy_matrix()),
    colData = S4Vectors::DataFrame(
      group = rep(c("A", "B"), each = 3),
      batch = rep(1:2, 3)
    ),
    rowData = S4Vectors::DataFrame(
      protein = c("PRO1", "PRO2", "PRO3", "PRO3"),
      peptide = paste0("PEP", 1:4),
      glycan_composition = c("H5N2", "H5N2", "H3N2", "H3N2")
    )
  )
}

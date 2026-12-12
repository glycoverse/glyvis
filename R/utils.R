#' Extract the expression matrix from a supported experiment container
#'
#' @param exp A `SummarizedExperiment` object.
#'
#' @returns A numeric matrix with variables in rows and samples in columns.
#' @noRd
.get_expr_mat <- function(exp) {
  as.matrix(SummarizedExperiment::assay(exp, 1))
}

#' Extract variable information from a supported experiment container
#'
#' @inheritParams .get_expr_mat
#' @returns A tibble with a `.variable` identifier column.
#' @noRd
.get_var_info <- function(exp) {
  .as_info_tibble(
    SummarizedExperiment::rowData(exp),
    ".variable",
    rownames(exp)
  )
}

#' Convert row or column data to an identifier-bearing tibble
#'
#' @param info A data-frame-like object containing row or column metadata.
#' @param id The identifier column name.
#' @param ids Identifiers stored in the container dimnames.
#'
#' @returns A tibble with `id` as its first column.
#' @noRd
.as_info_tibble <- function(info, id, ids) {
  info <- tibble::as_tibble(info)
  if (is.null(ids)) {
    ids <- as.character(seq_len(nrow(info)))
  }
  colnames(info) <- make.unique(c(id, colnames(info)))[-1L]
  id_info <- tibble::tibble(ids)
  colnames(id_info) <- id
  dplyr::bind_cols(id_info, info)
}

#' Fortify a supported experiment container
#'
#' @inheritParams .get_expr_mat
#'
#' @returns A long-form tibble containing abundance and row/column metadata.
#' @noRd
.fortify_experiment <- function(exp) {
  expr_mat <- .get_expr_mat(exp)
  variables <- rownames(expr_mat)
  samples <- colnames(expr_mat)
  if (is.null(variables)) {
    variables <- as.character(seq_len(nrow(expr_mat)))
  }
  if (is.null(samples)) {
    samples <- as.character(seq_len(ncol(expr_mat)))
  }

  samples_info <- tibble::as_tibble(SummarizedExperiment::colData(exp))
  variables_info <- tibble::as_tibble(SummarizedExperiment::rowData(exp))
  annotation_names <- make.unique(c(
    ".sample",
    ".variable",
    "value",
    names(samples_info),
    names(variables_info)
  ))[-seq_len(3)]
  names(samples_info) <- utils::head(annotation_names, ncol(samples_info))
  names(variables_info) <- utils::tail(annotation_names, ncol(variables_info))
  sample_index <- rep(seq_len(ncol(expr_mat)), times = nrow(expr_mat))
  variable_index <- rep(seq_len(nrow(expr_mat)), each = ncol(expr_mat))
  # Bind evaluated columns without letting annotations mask local variables.
  dplyr::bind_cols(
    .sample = samples[sample_index],
    samples_info[sample_index, , drop = FALSE],
    .variable = variables[variable_index],
    variables_info[variable_index, , drop = FALSE],
    value = as.vector(t(expr_mat))
  )
}

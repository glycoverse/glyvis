#' Logo Plot
#'
#' Draw a sequence logo from distinct site sequences. Position zero is the
#' glycosite. Letter heights use information content (bits) by default.
#' Positions with insufficient flanking amino acids will be padded with "X".
#' @param x A [glyexp::GlycoproteomicSE()] object.
#' @param n_aa The number of amino acids to the left and right of the glycosylation site.
#'   For example, if `n_aa = 5`, the resulting sequence will contain 11 amino acids.
#' @param fasta The path to the FASTA file containing protein sequences.
#'   If `glyclean::add_site_seq()` has been called on the experiment,
#'   this argument can be omitted. When `site_sequence` is missing and `fasta`
#'   is `NULL`, UniProt.ws is used to fetch protein sequences automatically.
#' @param tax_id The NCBI taxonomy ID used for UniProt.ws lookups. Defaults to 9606.
#' @param logo_args Named list of glyph options passed to
#'   [ggseqlogo::geom_logo()], for example `list(method = "prob")`. An explicit
#'   `logo_args$col_scheme` takes precedence over `palette`.
#' @param show_legend Show the residue colour key. By default, ggseqlogo's
#'   amino acid groups (Acidic, Basic, Hydrophobic, Neutral and Polar) use
#'   stable colours across panels.
#' @inheritParams glyvis_plot_options
#'
#' @returns A `tidyplot` object, also inheriting from `ggplot`.
#' @export
plot_logo <- function(
  x,
  ...,
  n_aa = 5L,
  fasta = NULL,
  tax_id = 9606L,
  logo_args = list(),
  show_legend = TRUE,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  UseMethod("plot_logo")
}

#' @rdname plot_logo
#' @export
plot_logo.GlycoproteomicSE <- function(
  x,
  ...,
  n_aa = 5L,
  fasta = NULL,
  tax_id = 9606L,
  logo_args = list(),
  show_legend = TRUE,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  .plot_exp_logo(
    x,
    n_aa,
    fasta,
    tax_id,
    ...,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette,
    show_legend = show_legend,
    logo_args = logo_args
  )
}

#' Internal function to plot logo plot
#' @param exp A `GlycoproteomicSE` object.
#' @param n_aa The number of amino acids to the left and right of the glycosylation site.
#'   For example, if `n_aa = 5`, the resulting sequence will contain 11 amino acids.
#' @param fasta The path to the FASTA file containing protein sequences.
#'   If `glyclean::add_site_seq()` has been called on the experiment,
#'   this argument can be omitted. When `site_sequence` is missing and `fasta`
#'   is `NULL`, UniProt.ws is used to fetch protein sequences automatically.
#' @param tax_id The NCBI taxonomy ID used for UniProt.ws lookups. Defaults to 9606.
#' @inheritParams glyvis_plot_options
#' @noRd
.plot_exp_logo <- function(
  exp,
  n_aa,
  fasta,
  tax_id,
  logo_args = list(),
  show_legend = TRUE,
  palette = NULL,
  width = NULL,
  height = NULL,
  ...
) {
  rlang::check_installed("ggseqlogo")
  checkmate::assert_flag(show_legend)
  checkmate::assert_integerish(n_aa, len = 1, lower = 0)
  checkmate::assert_string(fasta, null.ok = TRUE)
  checkmate::assert_integerish(tax_id, len = 1, lower = 1)
  var_info <- .get_var_info(exp)
  if (!"site_sequence" %in% colnames(var_info)) {
    if (is.null(fasta)) {
      exp <- .add_site_seq_uniprot(exp, n_aa, tax_id)
    } else {
      rlang::check_installed("glyclean")
      exp <- glyclean::add_site_seq(exp, fasta, n_aa)
    }
  }

  seq <- unique(.get_var_info(exp)$site_sequence)
  positions <- seq_len(nchar(seq[[1]]))
  n <- length(positions)
  relative <- positions - (n + 1) / 2
  if (is.null(width)) {
    width <- max(60, min(150, n * 5.7))
  }
  if (is.null(height)) {
    height <- 38
  }
  canvas <- data.frame(position = positions, height = 0)
  p <- .glyvis_plot(
    canvas,
    "position",
    "height",
    width = width,
    height = height,
    ...
  )
  if (is.null(logo_args$seq_type) && is.null(logo_args$namespace)) {
    logo_args$seq_type <- "aa"
  }
  if (is.null(logo_args$stack_width)) {
    logo_args$stack_width <- 0.89
  }
  logo <- suppressWarnings(
    rlang::exec(ggseqlogo::geom_logo, data = seq, !!!logo_args),
    classes = "lifecycle_warning_deprecated"
  )
  p <- suppressMessages(p + logo)
  group <- logo[[1]]$data$group
  if (is.null(logo_args$col_scheme)) {
    colours <- c(
      Acidic = glyvis_colors[2],
      Basic = glyvis_colors[1],
      Hydrophobic = .glyvis_ink,
      Neutral = glyvis_colors[4],
      Polar = glyvis_colors[3]
    )
    if (!is.null(palette) || !all(group %in% names(colours) | is.na(group))) {
      colours <- .glyvis_colours(group, palette)
    }
    p <- suppressMessages(
      p +
        scale_fill_manual(
          name = NULL,
          values = colours,
          na.value = .glyvis_neutral
        )
    )
  }
  if (show_legend) {
    guide <- if (is.numeric(group)) {
      guide_colourbar(direction = "horizontal")
    } else {
      keys <- .glyvis_keys(p, group, key_width = 3)
      guide_legend(ncol = keys$ncol, theme = theme(legend.byrow = TRUE))
    }
    p <- p + guides(fill = guide)
  }
  probability <- !is.null(logo_args$method) &&
    startsWith("probability", logo_args$method)
  space <- if (is.na(width)) 70 else width
  spacing <- p$theme$axis.text$size / .pt * if (n >= 21) 2.35 else 1.65
  step <- max(1, ceiling(n * spacing / space))
  ticks <- if (0 %in% relative) {
    relative %% step == 0
  } else {
    positions %% step == 0
  }
  suppressMessages(
    p +
      labs(
        x = "Position relative to glycosite",
        y = if (probability) "Probability" else "Information (bits)"
      ) +
      scale_x_continuous(
        limits = c(0.5, n + 0.5),
        expand = expansion(add = 0.1),
        breaks = positions[ticks],
        labels = relative[ticks]
      ) +
      scale_y_continuous(
        limits = function(x) range(x, 0, if (probability) 1 else round(max(x))),
        expand = expansion(mult = c(0, 0.035))
      ) +
      theme(
        legend.position = if (show_legend) "bottom" else "none",
        legend.background = element_blank(),
        legend.key.size = unit(3, "mm")
      )
  )
}

.add_site_seq_uniprot <- function(exp, n_aa, tax_id) {
  rlang::check_installed("UniProt.ws")

  var_info <- .get_var_info(exp)
  required_cols <- c("protein", "protein_site")
  missing_cols <- setdiff(required_cols, colnames(var_info))
  if (length(missing_cols) > 0) {
    cli::cli_abort(c(
      "UniProt.ws requires {.var {missing_cols}} column{?s} to add site sequence information.",
      "i" = "Provide {.arg fasta} or precompute site sequences with {.fn glyclean::add_site_seq}."
    ))
  }

  proteins <- unique(var_info$protein)
  if (anyNA(proteins) || any(!nzchar(proteins))) {
    cli::cli_abort(
      "{.var protein} must contain non-missing accessions for UniProt lookup."
    )
  }
  checkmate::assert_integerish(
    var_info$protein_site,
    lower = 1,
    any.missing = FALSE
  )

  seq_tbl <- .fetch_uniprot_sequences(proteins, tax_id)
  seq_tbl <- seq_tbl[!is.na(seq_tbl$Sequence), , drop = FALSE]
  seq_tbl <- seq_tbl[!duplicated(seq_tbl$From), , drop = FALSE]
  if (nrow(seq_tbl) == 0) {
    cli::cli_abort(
      "UniProt.ws did not return any sequences for the requested accessions."
    )
  }

  seq_map <- stats::setNames(seq_tbl$Sequence, seq_tbl$From)
  missing <- setdiff(proteins, names(seq_map))
  if (length(missing) > 0) {
    cli::cli_abort(c(
      "UniProt.ws did not return sequences for {length(missing)} accession{?s}.",
      "i" = "Missing accessions: {paste(missing, collapse = ', ')}."
    ))
  }

  site_sequence <- purrr::map2_chr(
    var_info$protein,
    var_info$protein_site,
    ~ .build_site_seq(seq_map[[.x]], .y, n_aa, .x)
  )
  SummarizedExperiment::rowData(exp)$site_sequence <- site_sequence
  exp
}

.fetch_uniprot_sequences <- function(proteins, tax_id) {
  tryCatch(
    {
      uniprot <- UniProt.ws::UniProt.ws(taxId = tax_id)
      UniProt.ws::select(
        uniprot,
        keys = proteins,
        columns = "sequence",
        keytype = "UniProtKB"
      )
    },
    error = function(e) {
      cli::cli_abort(
        c(
          "Failed to retrieve protein sequences from UniProt.",
          "i" = "For temporary service or connection failures, try again later.",
          "i" = 'To use local sequences, supply the search database FASTA: {.code plot_logo(x, fasta = "path/to/database.fasta")}.',
          "i" = "Alternatively, precompute {.var site_sequence} with {.fn glyclean::add_site_seq}."
        ),
        class = "glyvis_uniprot_error",
        parent = e
      )
    }
  )
}

.build_site_seq <- function(seq, site, n_aa, protein) {
  seq_len <- nchar(seq)
  if (site > seq_len) {
    cli::cli_abort(c(
      "Protein site {site} exceeds sequence length ({seq_len}) for {.val {protein}}.",
      "i" = "Check {.var protein_site} against the UniProt sequence."
    ))
  }
  start <- site - n_aa
  end <- site + n_aa
  left_pad <- max(0L, 1L - start)
  right_pad <- max(0L, end - seq_len)
  core <- substr(seq, max(1L, start), min(seq_len, end))
  paste0(strrep("X", left_pad), core, strrep("X", right_pad))
}

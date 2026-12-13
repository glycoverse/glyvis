#' N-glycan core, type, and branch distributions
#'
#' Summarize an N-glycan experiment across all samples, with glycan cartoons
#' drawn by [glydraw::geom_glycan()].
#'
#' @param x A [glyexp::GlycomicSE()] or [glyexp::GlycoproteomicSE()] with
#'   `glycan_structure` in its row annotations and `glycan_type = "N"` in
#'   its metadata.
#' @param weight Either `"equal"` (default) or `"abundance"`. Equal weighting
#'   counts distinct glycan structures in glycomics, or distinct combinations
#'   of `protein`, `protein_site`, and glycan structure in glycoproteomics.
#'   Abundance weighting uses [glydet::wsum()] to sum the original linear-scale
#'   abundances over all rows and samples. Duplicate measurements contribute
#'   their summed abundance. Missing abundances are omitted; negative or
#'   infinite values and recorded non-raw scales are rejected.
#' @inheritParams glyvis_plot_options
#' @param layout Pie labels can surround the sectors (`"radial"`) or form
#'   an aligned key (`"key"`). `"auto"` uses the key for more than four
#'   categories, a single category, or any share below 4%. Automatic dimensions
#'   account for the size of both text and cartoons.
#' @param digits Number of decimal places in pie percentages (0 to 6).
#'   Small positive shares are distinguished from zero.
#' @details
#' `plot_n_core_pie()` separates core fucosylation and bisecting GlcNAc into
#'   four combinations. Antennal fucose does not count as core fucose.
#' `plot_n_type_pie()` uses [glydet::n_glycan_type()] with
#'   `merge_mannose = TRUE`, labelled `oligomannose`, `hybrid`, and `complex`.
#'   Thus oligomannose includes both paucimannose and high-mannose glycans.
#'   Type cartoons are representative structures, not complete definitions.
#' `plot_n_branch_pie()` groups glycans by [glydet::n_antennae()], counting
#'   GlcNAc antennae attached to the core mannoses, excluding bisecting GlcNAc.
#'   Observed antenna counts (including zero) are ordered numerically. Each
#'   cartoon for zero to four antennae is a fixed core-and-antenna motif with
#'   unspecified linkages. Higher counts use the first input structure.
#'   Observed categories with zero total abundance remain visible.
#' `plot_n_branch_bar()` extracts branch motifs through
#'   [glymotif::extract_branch_motif()] and matches them with
#'   [glymotif::branch_motifs()], preserving the distinction between antennal
#'   and bisecting GlcNAc. Each glycan or site-specific glycoform contributes
#'   at most once to each branch type, even if it has repeated identical arms.
#'   Different branch types can overlap, so bar proportions need not sum to one.
#'   Cartoons above the bars show the extracted branches, without the core.
#'   Bars are ordered from highest to lowest value and share one colour
#'   (the first colour in `palette`, when supplied).
#'   Pie annotations follow their sectors and move apart when crowded.
#'   Bar limits reserve space for the actual cartoon heights.
#'
#' Missing structures and structures without the N-glycan core are excluded
#' with a warning. Invalid structure strings raise an error. Reducing-end
#' alditol status is ignored for classification, but retained when identifying
#' distinct glycoforms. Equal weighting counts annotated glycoforms regardless
#' of assay missingness or zero abundance. No sample-wise normalization is
#' applied. All-zero or entirely missing total abundance raises an error.
#'
#' @returns A `tidyplot`, also inheriting from `ggplot`. Its `data` contains
#'   `category`, `value`, `proportion`, and `glycan_structure`. Proportions use
#'   the total count or abundance of eligible N-glycoforms as the denominator.
#'   Pies retain zero-valued categories in `data` and in their cartoon labels.
#' @examples
#' if (all(vapply(c("glydet", "glydraw", "glymotif", "glyparse", "glyrepr"),
#'                requireNamespace, logical(1), quietly = TRUE))) {
#'   plot_n_core_pie(glyexp::real_experiment2)
#'   plot_n_type_pie(glyexp::real_experiment2, weight = "abundance")
#'   plot_n_branch_pie(glyexp::real_experiment2)
#'   plot_n_branch_bar(glyexp::real_experiment2)
#' }
#' @export
plot_n_core_pie <- function(
  x,
  ...,
  weight = "equal",
  layout = "auto",
  digits = 1L,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  input <- .n_plot_input(x, weight)
  fuc <- glydet::n_core_fuc(input$glycans) > 0
  bisect <- glydet::has_bisecting(input$glycans)
  index <- ifelse(fuc, 0L, 2L) + ifelse(bisect, 1L, 2L)
  labels <- c(
    "Fuc+ / Bisection+",
    "Fuc+ / Bisection-",
    "Fuc- / Bisection+",
    "Fuc- / Bisection-"
  )
  structures <- .n_core_cartoons()
  membership <- outer(index, seq_along(labels), `==`)
  df <- .n_plot_summary(input, membership, labels, structures)
  .n_pie(
    df,
    ...,
    layout = layout,
    digits = digits,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette
  )
}

#' @rdname plot_n_core_pie
#' @export
plot_n_type_pie <- function(
  x,
  ...,
  weight = "equal",
  layout = "auto",
  digits = 1L,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  input <- .n_plot_input(x, weight)
  type <- as.character(glydet::n_glycan_type(
    input$glycans,
    merge_mannose = TRUE
  ))
  type[type == "oligo-mannose"] <- "oligomannose"
  labels <- c("oligomannose", "hybrid", "complex")
  structures <- c(
    "Man(a1-3)[Man(a1-6)]Man(a1-6)[Man(a1-3)]Man(b1-4)GlcNAc(b1-4)GlcNAc(b1-",
    "GlcNAc(b1-2)Man(a1-3)[Man(a1-3)[Man(a1-6)]Man(a1-6)]Man(b1-4)GlcNAc(b1-4)GlcNAc(b1-",
    "GlcNAc(b1-2)Man(a1-3)[GlcNAc(b1-2)Man(a1-6)]Man(b1-4)GlcNAc(b1-4)GlcNAc(b1-"
  )
  df <- .n_plot_summary(input, outer(type, labels, `==`), labels, structures)
  .n_pie(
    df,
    ...,
    layout = layout,
    digits = digits,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette
  )
}

#' @rdname plot_n_core_pie
#' @export
plot_n_branch_pie <- function(
  x,
  ...,
  weight = "equal",
  layout = "auto",
  digits = 1L,
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  input <- .n_plot_input(x, weight)
  antennae <- glydet::n_antennae(input$glycans)
  if (anyNA(antennae)) {
    cli::cli_abort("Some N-glycans could not be classified unambiguously.")
  }
  counts <- sort(unique(antennae))
  labels <- paste(counts, ifelse(counts == 1, "antenna", "antennae"))
  structures <- unname(as.character(input$glycans[match(counts, antennae)]))
  motifs <- c(
    "Man(??-?)[Man(??-?)]Man(??-?)GlcNAc(??-?)GlcNAc(??-",
    "GlcNAc(??-?)Man(??-?)[Man(??-?)]Man(??-?)GlcNAc(??-?)GlcNAc(??-",
    "GlcNAc(??-?)Man(??-?)[GlcNAc(??-?)Man(??-?)]Man(??-?)GlcNAc(??-?)GlcNAc(??-",
    "GlcNAc(??-?)[GlcNAc(??-?)]Man(??-?)[GlcNAc(??-?)Man(??-?)]Man(??-?)GlcNAc(??-?)GlcNAc(??-",
    "GlcNAc(??-?)[GlcNAc(??-?)]Man(??-?)[GlcNAc(??-?)[GlcNAc(??-?)]Man(??-?)]Man(??-?)GlcNAc(??-?)GlcNAc(??-"
  )
  fixed <- counts %in% 0:4
  structures[fixed] <- motifs[counts[fixed] + 1L]
  df <- .n_plot_summary(
    input,
    outer(antennae, counts, `==`),
    labels,
    structures
  )
  .n_pie(
    df,
    ...,
    layout = layout,
    digits = digits,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette
  )
}

#' @rdname plot_n_core_pie
#' @export
plot_n_branch_bar <- function(
  x,
  ...,
  weight = "equal",
  title = NULL,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  palette = NULL
) {
  rlang::check_dots_empty()
  input <- .n_plot_input(x, weight)
  branches <- glymotif::extract_branch_motif(input$glycans)
  if (!length(branches)) {
    cli::cli_abort("No N-glycan branch motifs were found.")
  }
  membership <- glymotif::have_motifs(input$glycans, glymotif::branch_motifs())
  structures <- colnames(membership)
  df <- .n_plot_summary(
    input,
    membership,
    paste0("B", seq_along(structures)),
    structures
  )
  if (is.null(width)) {
    checkmate::assert_number(fontsize, lower = 1)
    label_font <- grid::gpar(fontsize = fontsize, fontfamily = family)
    label_widths <- vapply(
      as.character(df$category),
      function(label) {
        grob <- grid::textGrob(label, gp = label_font)
        grid::convertWidth(grid::grobWidth(grob), "mm", valueOnly = TRUE)
      },
      numeric(1)
    )
    # Leave 0.8 mm between the widest labels at adjacent tick positions.
    label_spacing_mm <- max(label_widths) + 0.8
    width <- max(50, (nrow(df) + 0.2) * label_spacing_mm)
  }
  .n_branch_plot(
    df,
    weight,
    ...,
    title = title,
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    palette = palette
  )
}

.n_core_cartoons <- function() {
  arms <- "Man(a1-3)"
  bisect <- "[GlcNAc(b1-4)]"
  stem <- "[Man(a1-6)]Man(b1-4)GlcNAc(b1-4)"
  fuc <- "[Fuc(a1-6)]"
  end <- "GlcNAc(b1-"
  c(
    paste0(arms, bisect, stem, fuc, end),
    paste0(arms, stem, fuc, end),
    paste0(arms, bisect, stem, end),
    paste0(arms, stem, end)
  )
}

.n_plot_input <- function(x, weight, core_set = NULL) {
  glycan_type <- if (is.null(core_set)) "N" else "O"
  description <- if (is.null(core_set)) "N-glycan" else "O-GalNAc"
  checkmate::assert_choice(weight, c("equal", "abundance"))
  rlang::check_installed(
    c(
      "glydet",
      "glydraw",
      "glymotif",
      "glyparse",
      "glyrepr"
    ),
    version = c("0.14.0", "0.9.0", "1.0.1", "1.0.1", "1.2.0")
  )
  checkmate::assert_multi_class(
    x,
    c("GlycomicSE", "GlycoproteomicSE")
  )
  meta <- S4Vectors::metadata(x)
  if (!identical(meta$glycan_type, glycan_type)) {
    cli::cli_abort(
      "These plots require metadata {.code glycan_type = {glycan_type}}."
    )
  }
  proteomics <- glyexp::is_glycoproteomic_se(x)
  info <- .get_var_info(x)
  if (!nrow(info)) {
    cli::cli_abort("No eligible {description} structures remain.")
  }
  required <- c(
    "glycan_structure",
    if (proteomics) c("protein", "protein_site")
  )
  missing <- setdiff(required, names(info))
  if (length(missing)) {
    cli::cli_abort("Missing row annotations: {.field {missing}}.")
  }
  original <- if (glyrepr::is_glycan_structure(info$glycan_structure)) {
    info$glycan_structure
  } else {
    glyparse::auto_parse(info$glycan_structure)
  }
  # The categories describe branching and substitution, independent of reduction.
  glycans <- glyparse::auto_parse(sub(
    "-ol\\(([^()]*)$",
    "(\\1",
    as.character(original)
  ))
  core <- "Hex(??-?)[Hex(??-?)]Hex(??-?)HexNAc(??-?)HexNAc(??-"
  keep <- if (!is.null(core_set)) {
    which(
      .o_core_index(glycans) %in% seq_len(if (core_set == "4cores") 4L else 8L)
    )
  } else {
    which(
      glymotif::have_motif(
        glycans,
        core,
        alignment = "core",
        ignore_linkages = TRUE
      ) %in%
        TRUE
    )
  }
  if (length(keep) < nrow(info)) {
    cli::cli_warn(
      "Excluded {nrow(info) - length(keep)} row{?s} with missing structures or without a selected {description} core."
    )
  }
  if (!length(keep)) {
    cli::cli_abort("No eligible {description} structures remain.")
  }
  info <- info[keep, , drop = FALSE]
  glycans <- glycans[keep]
  structures <- as.character(original[keep])
  if (
    proteomics &&
      any(vapply(
        info[c("protein", "protein_site")],
        function(z) any(is.na(z) | trimws(as.character(z)) == ""),
        logical(1)
      ))
  ) {
    cli::cli_abort(
      "Site-specific glycoforms require non-missing {.field protein} and {.field protein_site} annotations."
    )
  }
  if (weight == "equal") {
    keys <- data.frame(structure = as.character(original[keep]))
    if (proteomics) {
      keys <- cbind(keys, as.data.frame(info[c("protein", "protein_site")]))
    }
    unique_rows <- !duplicated(keys)
    glycans <- glycans[unique_rows]
    structures <- structures[unique_rows]
    abundance <- matrix(1, nrow = length(glycans), ncol = 1)
  } else {
    if (.resolve_plot_transformation(x, FALSE)$input_scale != "raw") {
      cli::cli_abort(
        "Abundance weighting requires raw, linear-scale abundances."
      )
    }
    abundance <- .get_expr_mat(x)[keep, , drop = FALSE]
    if (any(is.infinite(abundance) | abundance < 0, na.rm = TRUE)) {
      cli::cli_abort("Abundances must be non-negative and finite, or missing.")
    }
  }
  total <- sum(abundance, na.rm = TRUE)
  if (!is.finite(total) || total <= 0) {
    cli::cli_abort(
      "The total eligible count or abundance must be positive and finite."
    )
  }
  list(
    glycans = glycans,
    structures = structures,
    abundance = abundance,
    total = total,
    weight = weight
  )
}

.n_plot_summary <- function(input, membership, labels, structures) {
  if (anyNA(membership)) {
    cli::cli_abort("Some N-glycans could not be classified unambiguously.")
  }
  weighted_sum <- glydet::wsum(.data$.present)
  values <- vapply(
    seq_len(ncol(membership)),
    function(i) {
      sum(weighted_sum(
        input$abundance,
        tibble::tibble(.present = as.numeric(membership[, i]))
      ))
    },
    numeric(1)
  )
  tibble::tibble(
    category = factor(labels, levels = labels),
    value = values,
    proportion = values / input$total,
    glycan_structure = structures
  )
}

.n_branch_plot <- function(
  df,
  weight,
  width = 50,
  height = 50,
  palette = NULL,
  ...
) {
  df <- df[order(df$value, decreasing = TRUE), , drop = FALSE]
  df$category <- factor(df$category, levels = as.character(df$category))
  peak <- max(df$value)
  if (peak == 0) {
    peak <- 1
  }
  df$cartoon_y <- df$value + peak * 0.025
  # Use glydraw's native panel dimensions, excluding standalone export borders.
  dimensions <- vapply(
    df$glycan_structure,
    function(structure) {
      cartoon <- glydraw::draw_cartoon(
        structure,
        orient = "up",
        show_linkage = FALSE
      )
      attr(cartoon, "glydraw_panel_size_px")[c("width", "height")] / 300 * 25.4
    },
    numeric(2)
  )
  panel_width <- if (is.null(width) || is.na(width)) 50 else width
  panel_height <- if (is.null(height) || is.na(height)) 50 else height
  slot_width <- panel_width / (nrow(df) + 0.2)
  cartoon_size <- min(
    0.22,
    0.9 * slot_width / max(dimensions["width", ]),
    0.5 * panel_height / max(dimensions["height", ])
  )
  cartoon_height <- dimensions["height", ] * cartoon_size
  top_gap <- min(2, panel_height * 0.05)
  upper <- max(df$cartoon_y / (1 - (cartoon_height + top_gap) / panel_height))
  p <- .glyvis_plot(
    df,
    "category",
    "value",
    width = width,
    height = height,
    palette = palette,
    ...
  )
  y_scale <- p$scales$get_scales("y")
  y_scale$limits <- c(0, upper)
  y_scale$expand <- expansion(mult = 0)
  p +
    geom_col(
      fill = if (is.null(palette)) glyvis_colors[1] else palette[[1]],
      width = 0.65,
      show.legend = FALSE
    ) +
    glydraw::geom_glycan(
      aes(y = .data$cartoon_y, structure = .data$glycan_structure),
      orient = "up",
      vjust = 0,
      size = cartoon_size,
      show_linkage = FALSE,
      show.legend = FALSE
    ) +
    labs(
      x = "Branch motif",
      y = if (weight == "equal") {
        "Glycan / site-specific glycoform count"
      } else {
        "Pooled abundance"
      }
    ) +
    theme(legend.position = "none")
}

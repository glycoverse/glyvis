.glyvis_text_mm <- function(labels, fontsize, family, face = "plain") {
  # Measuring text in a script must not open an implicit Rplots.pdf.
  if (grDevices::dev.cur() == 1L) {
    grDevices::pdf(NULL)
    on.exit(grDevices::dev.off())
  }
  style <- grid::gpar(
    fontsize = fontsize,
    fontfamily = family,
    fontface = face,
    lineheight = 1
  )
  vapply(
    labels,
    function(x) {
      grob <- grid::textGrob(x, gp = style)
      c(
        width = grid::convertWidth(grid::grobWidth(grob), "mm", TRUE),
        height = grid::convertHeight(grid::grobHeight(grob), "mm", TRUE)
      )
    },
    numeric(2)
  )
}

# Fit titles and identifier keys at their displayed size. Break only the
# displayed copy and retain any deliberate line breaks.
.glyvis_fit_text <- function(labels, width, fontsize, family, face = "plain") {
  result <- labels
  chars <- max(nchar(labels))
  if (chars * fontsize / .pt <= width) {
    return(labels)
  }
  while (chars > 1L) {
    span <- max(.glyvis_text_mm(result, fontsize, family, face)["width", ])
    if (span <= width) {
      break
    }
    chars <- max(1L, floor(chars * 0.96 * width / span))
    result <- .glyvis_wrap(labels, chars)
  }
  result
}

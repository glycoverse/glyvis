# glydraw sizes its panels in pixels at 300 dpi. Measure the same unlabelled
# cartoons we draw so spacing remains physical, even for asymmetric structures.
.glyvis_cartoon_mm <- function(structures, orient = "left") {
  vapply(
    structures,
    function(structure) {
      cartoon <- glydraw::draw_cartoon(
        structure,
        orient = orient,
        show_linkage = FALSE
      )
      attr(cartoon, "glydraw_panel_size_px")[c("width", "height")] / 300 * 25.4
    },
    numeric(2)
  )
}

.glyvis_text_mm <- function(labels, fontsize, family, face = "plain") {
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

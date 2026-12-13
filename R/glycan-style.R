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

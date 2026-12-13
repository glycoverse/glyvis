# Both kinds of matrix keep a single fill scale. The separate colour
# aesthetic can then identify samples without rescaling the measured values.
.glyvis_matrix <- function(
  df,
  x,
  y,
  value,
  palette,
  limits,
  na_col,
  show_x,
  show_y,
  raster,
  upper = FALSE,
  right = upper,
  ...
) {
  checkmate::assert_flag(raster, null.ok = TRUE)
  if (is.null(raster)) {
    raster <- nrow(df) > 10000L
  }
  p <- .glyvis_plot(df, x, y, value, palette = palette, ...)
  colour_scale <- p$scales$get_scales("colour")
  colour_scale$guide <- "none"
  x_axis <- p$scales$get_scales("x")
  y_axis <- p$scales$get_scales("y")
  x_axis$labels <- y_axis$labels <- identity
  if (upper) {
    x_axis$position <- "top"
  }
  if (right) {
    y_axis$position <- "right"
  }
  nx <- nlevels(df[[x]])
  ny <- nlevels(df[[y]])
  space <- p$tidyplot$width
  if (is.na(space)) {
    space <- 65
  }
  text_mm <- p$theme$axis.text$size / .pt
  rotate <- nx * (max(nchar(levels(df[[x]]))) * 0.57 + 1) * text_mm > space
  if (rotate) {
    x_axis$labels <- .matrix_labels(space / nx, text_mm)
  }
  y_axis$labels <- .matrix_labels(p$tidyplot$height / ny, text_mm)
  if (raster) {
    p <- p + geom_raster(interpolate = FALSE)
  } else {
    border <- if (max(nx, ny) <= 18L) "white" else NA_character_
    p <- p +
      geom_tile(
        aes(colour = after_scale(!!border)),
        linewidth = 0.18
      )
  }
  if (length(palette) == 1L) {
    palette <- c("white", palette)
  }
  # Replace the continuous scale provided by the tidyplot canvas.
  p <- suppressMessages(
    p +
      scale_fill_gradientn(
        colours = palette,
        limits = limits,
        na.value = na_col,
        guide = guide_colourbar(
          display = "raster",
          nbin = 128,
          order = 1,
          theme = theme(
            legend.key.width = unit(3.2, "mm"),
            legend.key.height = unit(29, "mm")
          )
        )
      )
  )
  p +
    labs(x = NULL, y = NULL) +
    theme(
      axis.ticks = element_blank(),
      axis.line = element_blank(),
      axis.text.x = if (show_x) {
        element_text(
          angle = if (rotate) 90 else 0,
          hjust = if (rotate) as.numeric(!upper) else 0.5,
          vjust = 0.5,
          margin = margin(t = if (upper) 0 else 3, b = if (upper) 3 else 0)
        )
      } else {
        element_blank()
      },
      axis.text.y = if (show_y) {
        element_text(
          hjust = as.numeric(!right),
          margin = margin(r = if (right) 0 else 3, l = if (right) 3 else 0)
        )
      } else {
        element_blank()
      },
      legend.position = "right",
      legend.background = element_blank(),
      legend.box.spacing = unit(3, "mm")
    )
}

# Only wrap a long identifier if all its lines fit inside its row or column.
.matrix_labels <- function(space, text_mm) {
  if (is.na(space) || space < 2.5 * text_mm) {
    return(identity)
  }
  lines <- floor(space / (1.25 * text_mm))
  function(x) {
    wrapped <- .glyvis_wrap(x, 20)
    fits <- lengths(strsplit(wrapped, "\n", fixed = TRUE)) <= lines
    ifelse(fits, wrapped, x)
  }
}

# Compare the actual rendered fill with light and dark type, including any
# transparency over white. after_scale() also handles user-replaced scales.
.glyvis_text_colour <- function(fill) {
  rgba <- grDevices::col2rgb(fill, alpha = TRUE) / 255
  rgb <- 1 - sweep(1 - rgba[1:3, , drop = FALSE], 2, rgba[4, ], "*")
  linear <- ifelse(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
  luminance <- colSums(linear * c(0.2126, 0.7152, 0.0722))
  ifelse(luminance < 0.19, "white", "#101820")
}

# The glyvis theme and colour palettes

Use the same typography and colours as glyvis in companion ggplot2
panels. The theme leaves plot dimensions and data scales to the caller.

## Usage

``` r
theme_glyvis(
  base_size = 9,
  base_family = "sans",
  grid = c("none", "x", "y", "both")
)

glyvis_palette(n = NULL, type = c("discrete", "diverging", "sequential"))
```

## Arguments

- base_size:

  Base type size in points.

- base_family:

  Font family passed to the graphics device.

- grid:

  Which major grid lines to draw. `"x"` draws vertical lines at x breaks
  and `"y"` draws horizontal lines at y breaks.

- n:

  Number of colours. `NULL` returns all anchors. Discrete palettes keep
  the first colours fixed as groups are added. For continuous palettes,
  colours are interpolated in Lab space.

- type:

  Use `"discrete"` for groups, `"diverging"` for signed values with a
  meaningful centre, or `"sequential"` for ordered magnitudes.

## Value

`theme_glyvis()` returns a complete ggplot2 theme. `glyvis_palette()`
returns a character vector of hex colours.

## See also

[glyvis_plot_options](https://glycoverse.github.io/glyvis/dev/reference/glyvis_plot_options.md)

## Examples

``` r
groups <- c("Control", "Treatment")
colours <- stats::setNames(glyvis_palette(2), groups)
df <- data.frame(x = 1:4, y = c(2, 4, 3, 5), group = rep(groups, 2))
ggplot2::ggplot(df, ggplot2::aes(x, y, colour = group)) +
  ggplot2::geom_point(size = 2) +
  ggplot2::scale_colour_manual(values = colours) +
  theme_glyvis()

glyvis_palette(7, type = "diverging")
#> [1] "#285A92" "#6A96C0" "#AFCBE2" "#F8F8F6" "#F0BBA8" "#D67C65" "#AD392E"
```

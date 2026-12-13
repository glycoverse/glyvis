.n_pie_label_layout <- function(
  angles,
  present,
  half_width,
  half_height,
  gap = 0.08
) {
  label_angles <- angles
  # Zero-valued categories have no sector: place them in unused angular gaps.
  for (i in setdiff(seq_along(angles), present)) {
    occupied <- sort(label_angles[present] %% (2 * pi))
    gaps <- diff(c(occupied, occupied[1] + 2 * pi))
    widest <- which.max(gaps)
    label_angles[i] <- (occupied[widest] + gaps[widest] / 2) %% (2 * pi)
    present <- c(present, i)
  }
  centres <- function(theta) {
    # Clear the circle's tangent with the complete cartoon-and-text box.
    radius <- 1 +
      gap +
      half_width * abs(sin(theta)) +
      half_height * abs(cos(theta))
    cbind(x = radius * sin(theta), y = radius * cos(theta))
  }
  if (length(angles) == 1L) {
    return(centres(label_angles))
  }
  pairs <- utils::combn(seq_along(angles), 2)
  for (iteration in seq_len(720)) {
    moved <- FALSE
    for (pair in seq_len(ncol(pairs))) {
      i <- pairs[1, pair]
      j <- pairs[2, pair]
      positions <- centres(label_angles)
      overlap <- abs(positions[i, ] - positions[j, ]) <
        c(sum(half_width[c(i, j)]) + 0.06, sum(half_height[c(i, j)]) + 0.06)
      if (all(overlap)) {
        direction <- sign(
          (label_angles[j] - label_angles[i] + pi) %%
            (2 * pi) -
            pi
        )
        if (direction == 0) {
          direction <- 1
        }
        label_angles[c(i, j)] <- label_angles[c(i, j)] +
          c(-1, 1) * direction * 0.015
        moved <- TRUE
      }
    }
    if (!moved) break
  }
  positions <- centres(label_angles)
  collides <- function(positions) {
    any(vapply(
      seq_len(ncol(pairs)),
      function(k) {
        i <- pairs[1, k]
        j <- pairs[2, k]
        all(
          abs(positions[i, ] - positions[j, ]) <
            c(sum(half_width[c(i, j)]), sum(half_height[c(i, j)]))
        )
      },
      logical(1)
    ))
  }
  # A bounded relaxation must never return a still-overlapping arrangement.
  # Four exterior corners provide a collision-free fallback for three/four labels.
  if (length(angles) > 4L && collides(positions)) {
    label_angles <- 2 * pi * (seq_along(angles) - 1) / length(angles)
    positions <- centres(label_angles)
    while (collides(positions)) {
      positions <- positions * 1.05
    }
  }
  if (collides(positions)) {
    corners <- cbind(
      x = c(-1, 1, -1, 1) * (max(half_width) + 0.8),
      y = c(-1, -1, 1, 1) * (max(half_height) + 0.8)
    )
    assignments <- as.matrix(expand.grid(rep(list(1:4), length(angles))))
    assignments <- assignments[
      apply(assignments, 1, function(x) !anyDuplicated(x)),
      ,
      drop = FALSE
    ]
    costs <- apply(assignments, 1, function(x) {
      sum((corners[x, ] - positions)^2)
    })
    positions <- corners[assignments[which.min(costs), ], , drop = FALSE]
  }
  positions
}

.pie_percent <- function(x, digits) {
  fmt <- function(x) paste0(formatC(x, format = "f", digits = digits), "%")
  step <- 10^-digits
  percent <- fmt(100 * x)
  percent[x > 0 & x * 100 < step] <- paste0("<", fmt(step))
  percent[x < 1 & x * 100 > 100 - step] <- paste0(">", fmt(100 - step))
  percent
}

.n_pie_labels <- function(
  df,
  angles,
  fontsize,
  family,
  cartoon_size,
  unit_mm,
  layout = "radial",
  digits = 1L,
  gap = 0.08
) {
  df$name <- gsub(" / ", "\n", as.character(df$category), fixed = TRUE)
  substr(df$name, 1, 1) <- toupper(substr(df$name, 1, 1))
  df$percent <- .pie_percent(df$proportion, digits)
  df$text <- paste(df$name, df$percent, sep = "\n")
  names_mm <- .glyvis_text_mm(df$name, fontsize, family)
  values_mm <- .glyvis_text_mm(df$percent, fontsize, family, "bold")
  cartoon <- "glycan_structure" %in% names(df)
  icons <- if (cartoon) {
    .glyvis_cartoon_mm(df$glycan_structure) * cartoon_size
  } else {
    matrix(
      0,
      nrow = 2,
      ncol = nrow(df),
      dimnames = list(c("width", "height"), NULL)
    )
  }
  if (layout == "key") {
    # Each row carries its own colour, symbol, category and right-aligned share.
    # Reserve the widest entry per column, even for zero-valued categories.
    row_height <- max(
      7,
      max(names_mm["height", ], values_mm["height", ], icons["height", ]) + 2
    )
    key <- unit_mm + 5
    icon <- key + 3.5 + max(icons["width", ]) / 2
    name <- key + 3.5 + if (cartoon) max(icons["width", ]) + 2 else 0
    value <- name + max(names_mm["width", ]) + 3 + max(values_mm["width", ])
    df$box_width <- (value - key + 2) / unit_mm
    df$box_height <- (row_height - 0.5) / unit_mm
    df$label_x <- (value + key - 2) / (2 * unit_mm)
    df$label_y <- ((nrow(df) + 1) / 2 - seq_len(nrow(df))) *
      row_height /
      unit_mm
    df$key_x <- key / unit_mm
    df$cartoon_x <- icon / unit_mm
    df$name_x <- name / unit_mm
    df$percent_x <- value / unit_mm
    df$cartoon_y <- df$name_y <- df$percent_y <- df$label_y
    return(df)
  }

  # Measure the label and its percentage independently to allow bold numbers.
  h <- names_mm["height", ] + 1 + values_mm["height", ]
  half_width <- (pmax(
    names_mm["width", ],
    values_mm["width", ],
    icons["width", ]
  ) +
    1.5) /
    (2 * unit_mm)
  half_height <- (icons["height", ] + h + if (cartoon) 2.5 else 1.5) /
    (2 * unit_mm)
  positions <- .n_pie_label_layout(
    angles,
    which(df$value > 0),
    half_width,
    half_height,
    gap
  )
  df$box_width <- 2 * half_width
  df$box_height <- 2 * half_height
  df$label_x <- positions[, "x"]
  df$label_y <- positions[, "y"]
  df$anchor_x <- sin(angles)
  df$anchor_y <- cos(angles)
  dx <- df$label_x - df$anchor_x
  dy <- df$label_y - df$anchor_y
  edge <- pmin(half_width / abs(dx), half_height / abs(dy))
  df$line_x <- df$label_x - edge * dx
  df$line_y <- df$label_y - edge * dy
  df$cartoon_x <- df$name_x <- df$percent_x <- df$label_x
  df$cartoon_y <- df$label_y + (h + 1) / (2 * unit_mm)
  text_y <- df$label_y
  if (cartoon) {
    text_y <- text_y - (icons["height", ] + 1) / (2 * unit_mm)
  }
  df$name_y <- text_y + (values_mm["height", ] + 1) / (2 * unit_mm)
  df$percent_y <- text_y - (names_mm["height", ] + 1) / (2 * unit_mm)
  df
}

.n_pie <- function(
  df,
  layout = "auto",
  digits = 1L,
  width = NULL,
  height = NULL,
  fontsize = 9,
  family = "sans",
  ...
) {
  checkmate::assert_number(fontsize, lower = 1, finite = TRUE)
  checkmate::assert_choice(layout, c("auto", "radial", "key"))
  checkmate::assert_int(digits, lower = 0, upper = 6)
  if (layout == "auto") {
    crowded <- !nrow(df) %in% 2:4 || any(df$proportion < 0.04)
    layout <- if (crowded) "key" else "radial"
  }
  keyed <- layout == "key"
  ends <- cumsum(df$proportion)
  starts <- c(0, utils::head(ends, -1))
  angles <- 2 * pi * (starts + ends) / 2
  df$x <- df$y <- 0
  polygons <- lapply(which(df$value > 0), function(i) {
    theta <- seq(
      2 * pi * starts[i],
      2 * pi * ends[i],
      length.out = max(3, ceiling(360 * df$proportion[i]))
    )
    data.frame(
      category = df$category[i],
      x = if (df$proportion[i] == 1) sin(theta) else c(0, sin(theta), 0),
      y = if (df$proportion[i] == 1) cos(theta) else c(0, cos(theta), 0)
    )
  })
  radius <- if (keyed) min(22, max(14, 3.6 * nrow(df))) else 15
  type_size <- fontsize * 0.88
  cartoon_size <- if (nrow(df) >= 6) 0.15 else 0.125
  labels <- .n_pie_labels(
    df,
    angles,
    type_size,
    family,
    cartoon_size,
    radius,
    layout,
    digits,
    gap = 0.34
  )
  # Use the actual outer bounds instead of a square centred on the pie.
  # A common physical scale keeps the sectors circular on rectangular panels.
  limits <- function(x, span) range(-1, 1, x - span / 2, x + span / 2)
  xlim <- limits(labels$label_x, labels$box_width)
  ylim <- limits(labels$label_y, labels$box_height)
  needed <- c(diff(xlim), diff(ylim)) * radius + 2.5
  fit <- min(1, width / needed[1], height / needed[2], na.rm = TRUE)
  if (is.null(width)) {
    width <- needed[1] * fit
  }
  if (is.null(height)) {
    height <- needed[2] * fit
  }
  if (type_size * fit < 5) {
    cli::cli_warn(
      "Small pie annotations. Increase the panel dimensions or use automatic sizing."
    )
  }
  extent <- c(width, height)
  extent[is.na(extent)] <- needed[is.na(extent)] * fit
  extent <- extent / (2 * radius * fit)
  p <- .glyvis_plot(
    df,
    "x",
    "y",
    "category",
    width = width,
    height = height,
    fontsize = fontsize,
    family = family,
    ...
  )
  for (aesthetic in c("fill", "colour")) {
    colour_scale <- p$scales$get_scales(aesthetic)
    colour_scale$drop <- FALSE
  }
  for (axis in c("x", "y")) {
    scale <- p$scales$get_scales(axis)
    scale$breaks <- NULL
  }
  separate <- min(df$proportion[df$value > 0]) > 0.005
  p <- p +
    geom_polygon(
      data = do.call(rbind, polygons),
      aes(
        x = .data$x,
        y = .data$y,
        fill = .data$category,
        group = .data$category
      ),
      inherit.aes = FALSE,
      colour = if (separate) "white" else NA,
      linewidth = 0.27
    )
  if (keyed) {
    p <- p +
      geom_point(
        data = labels,
        aes(x = .data$key_x, y = .data$label_y, colour = .data$category),
        inherit.aes = FALSE,
        shape = 15,
        size = 3.3 * fit
      )
  } else {
    p <- p +
      geom_segment(
        data = labels[labels$value > 0, , drop = FALSE],
        aes(
          x = .data$anchor_x,
          y = .data$anchor_y,
          xend = .data$line_x,
          yend = .data$line_y,
          colour = .data$category
        ),
        inherit.aes = FALSE,
        linewidth = 0.27
      )
  }
  if ("glycan_structure" %in% names(df)) {
    p <- p +
      glydraw::geom_glycan(
        data = labels,
        aes(
          x = .data$cartoon_x,
          y = .data$cartoon_y,
          structure = .data$glycan_structure
        ),
        inherit.aes = FALSE,
        size = cartoon_size * fit,
        show_linkage = FALSE
      )
  }
  p +
    geom_text(
      data = labels,
      aes(x = .data$name_x, y = .data$name_y, label = .data$name),
      inherit.aes = FALSE,
      colour = .glyvis_ink,
      hjust = if (keyed) 0 else 0.5,
      size = type_size * fit / .pt,
      family = family,
      lineheight = 1
    ) +
    geom_text(
      data = labels,
      aes(x = .data$percent_x, y = .data$percent_y, label = .data$percent),
      inherit.aes = FALSE,
      colour = .glyvis_ink,
      hjust = if (keyed) 1 else 0.5,
      size = type_size * fit / .pt,
      family = family,
      fontface = "bold"
    ) +
    coord_fixed(
      xlim = mean(xlim) + c(-1, 1) * extent[1],
      ylim = mean(ylim) + c(-1, 1) * extent[2],
      expand = FALSE,
      clip = "off"
    ) +
    labs(x = NULL, y = NULL) +
    theme(
      axis.text.x = element_blank(),
      axis.text.y = element_blank(),
      axis.ticks = element_blank(),
      axis.line = element_blank(),
      panel.grid = element_blank(),
      legend.position = "none"
    )
}

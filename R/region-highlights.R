#' Add highlighted regions to a Manhattan plot
#'
#' Draws colored rectangular bands behind specified genomic regions.
#' Useful for marking known GWAS loci, MHC region, or custom regions
#' of interest.
#'
#' @param plt A ggplot object from [manhattan_plot()] or similar.
#' @param regions Regions as a [GenomicRanges::GRanges] object. Optional
#'   metadata columns: `label`, `color`, `alpha`.
#' @param color Default fill color for regions (if not specified per region).
#' @param alpha Default transparency.
#' @param label_size Font size for region labels.
#' @param label_y Y-axis position for labels ("top" or numeric value).
#' @param border If TRUE, draw a border around regions.
#' @param border_color Border color.
#' @return The ggplot object with region highlights added.
#' @export
#' @examples
#' data(example_gwas)
#' plt <- manhattan_plot(example_gwas)
#' regions <- GenomicRanges::GRanges(
#'   c("chr6:25000000-35000000", "chr1:5000000-20000000"),
#'   label = c("MHC", "1p36")
#' )
#' highlight_regions(plt, regions)
highlight_regions <- function(plt,
                              regions,
                              color = "#FFD700",
                              alpha = 0.15,
                              label_size = 2.5,
                              label_y = "top",
                              border = FALSE,
                              border_color = "grey40") {

  if (!inherits(plt, "ggplot")) {
    cli_abort("{.arg plt} must be a ggplot object (e.g., from manhattan_plot()).")
  }

  if (!methods::is(regions, "GRanges")) .abort_not_granges("regions", regions)
  regions <- .ranges_to_df(regions)

  if (!"color" %in% names(regions)) regions$color <- color
  if (!"alpha" %in% names(regions)) regions$alpha <- alpha

  build <- ggplot2::ggplot_build(plt)
  y_range <- build$layout$panel_params[[1]]$y.range
  y_max <- y_range[2]

  for (i in seq_len(nrow(regions))) {
    r <- regions[i, ]

    x_start <- .chr_bp_to_cum(r$chr, r$start, plt)
    x_end <- .chr_bp_to_cum(r$chr, r$end, plt)

    if (is.na(x_start) || is.na(x_end)) next

    rect_df <- data.frame(
      xmin = x_start, xmax = x_end,
      ymin = -Inf, ymax = Inf
    )

    plt <- plt + geom_rect(
      data = rect_df,
      aes(xmin = .data$xmin, xmax = .data$xmax,
          ymin = .data$ymin, ymax = .data$ymax),
      fill = r$color, alpha = r$alpha,
      inherit.aes = FALSE
    )

    if (border) {
      plt <- plt + geom_rect(
        data = rect_df,
        aes(xmin = .data$xmin, xmax = .data$xmax,
            ymin = .data$ymin, ymax = .data$ymax),
        fill = NA, color = border_color, linewidth = 0.3,
        inherit.aes = FALSE
      )
    }

    if ("label" %in% names(regions) && !is.na(r$label)) {
      label_ypos <- if (is.character(label_y) && label_y == "top") {
        y_max * 0.95
      } else {
        as.numeric(label_y)
      }

      label_df <- data.frame(
        x = (x_start + x_end) / 2,
        y = label_ypos,
        label = r$label
      )

      plt <- plt + ggplot2::geom_text(
        data = label_df,
        aes(x = .data$x, y = .data$y, label = .data$label),
        size = label_size, fontface = "bold", color = "grey30",
        inherit.aes = FALSE
      )
    }
  }

  plt
}

#' Convert chr + bp to cumulative x position from a Manhattan plot
#' @noRd
.chr_bp_to_cum <- function(chr, bp, plt) {
  d <- plt$data
  if (!all(c("CHR", "BP", "BP_CUM") %in% names(d))) return(NA_real_)
  i <- which(d$CHR == chr)[1]
  if (is.na(i)) return(NA_real_)
  bp + d$BP_CUM[i] - d$BP[i]
}

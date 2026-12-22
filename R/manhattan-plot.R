#' Manhattan plot
#'
#' Create a genome-wide Manhattan plot from GWAS summary statistics.
#' Returns a ggplot2 object for further customization.
#'
#' @param data A `gwas_data` object or data.frame with GWAS results.
#' @param chr,bp,p,snp Column name overrides (auto-detected if NULL).
#' @param colors Two-color vector for alternating chromosomes.
#' @param point_size Point size.
#' @param alpha Point transparency.
#' @param genome_wide Genome-wide significance threshold (p-value).
#' @param suggestive Suggestive significance threshold.
#' @param threshold_colors Colors for significance lines.
#' @param highlight_snps Character vector of SNP IDs to highlight.
#' @param highlight_color Color for highlighted SNPs.
#' @param highlight_size Size for highlighted points.
#' @param label_snps Character vector of SNP IDs to label.
#' @param label_top_n Label the top N most significant SNPs.
#' @param label_column Column to use for label text.
#' @param downsample Thin points that would overlap. The panel is split into
#'   a grid of 2,000 by 1,000 cells and one point, the most significant, is
#'   drawn per cell; highlighted and labeled SNPs are always drawn. A cell is
#'   much smaller than a point, so with opaque points the plot looks the
#'   same; with `alpha` below 1 dense areas can look slightly lighter.
#' @param downsample_n Thin only when there are more than this many points.
#' @param chromosomes Subset of chromosomes to plot (integer vector).
#' @param chr_labels Custom chromosome labels. Options: NULL (all labels),
#'   `"odd"` (only odd-numbered chromosomes labeled), or a character
#'   vector of labels (same length as displayed chromosomes).
#' @param y_metric What to plot on the y-axis. `"p"` (default) shows
#'   -log10(p). `"beta_min"` shows the lower confidence bound of the
#'   absolute effect size: |beta| - 2*SE. Variants whose confidence
#'   interval overlaps zero are excluded. This highlights variants with
#'   large, robust effect sizes rather than just small p-values.
#' @param y_limit Upper y-axis limit for -log10(p).
#' @param y_truncate Break the y-axis for datasets with extreme peaks. A
#'   single value shows 0 to that value at full scale and compresses
#'   everything above it into a band above the break (nothing is dropped),
#'   e.g. `y_truncate = 15`. A vector of two values `c(break_from, resume_at)`
#'   instead cuts out the middle region: `y_truncate = c(15, 50)` shows 0-15
#'   at full scale, drops 15-50, then shows 50+ above the break. Units are
#'   -log10(p).
#' @param title Plot title.
#' @return A ggplot object.
#' @export
#' @examples
#' data(example_gwas, package = "ggwas")
#'
#' # Basic Manhattan plot
#' manhattan_plot(example_gwas)
#'
#' # Label top hits with a different palette
#' manhattan_plot(example_gwas, label_top_n = 5, colors = gwas_palette("vibrant"))
#'
#' # Nature journal style
#' manhattan_plot(example_gwas, label_top_n = 3) + theme_nature()
#'
#' # Lancet palette with Science theme
#' manhattan_plot(example_gwas, colors = gwas_palette("lancet")) + theme_science()
#'
#' # Subset chromosomes
#' manhattan_plot(example_gwas, chromosomes = seq_len(10))
#'
#' # NEJM palette
#' manhattan_plot(example_gwas, colors = gwas_palette("nejm"), label_top_n = 3)
#'
#' # Broken y-axis: cut 10-50, show 0-10 and 50+
#' manhattan_plot(example_gwas, y_truncate = c(10, 50))
#'
#' # Single value: auto-detect resume point
#' manhattan_plot(example_gwas, y_truncate = 10)
#'
#' # Custom significance threshold (Bonferroni for 500k SNPs)
#' manhattan_plot(example_gwas, genome_wide = 0.05 / 500000)
#'
#' # No threshold lines
#' manhattan_plot(example_gwas, genome_wide = NULL, suggestive = NULL)
#'
#' # Label only odd chromosomes (less crowded x-axis)
#' manhattan_plot(example_gwas, chr_labels = "odd")
#'
#' # Effect-size confidence bound (|beta| - 2*SE)
#' manhattan_plot(example_gwas, y_metric = "beta_min")
manhattan_plot <- function(data,
                           chr = NULL,
                           bp = NULL,
                           p = NULL,
                           snp = NULL,
                           colors = c("#1A5276", "#76D7C4"),
                           point_size = 0.8,
                           alpha = 1,
                           genome_wide = 5e-8,
                           suggestive = 1e-5,
                           threshold_colors = c("#E74C3C", "#3498DB"),
                           highlight_snps = NULL,
                           highlight_color = "#E74C3C",
                           highlight_size = 2,
                           label_snps = NULL,
                           label_top_n = NULL,
                           label_column = "SNP",
                           downsample = TRUE,
                           downsample_n = 200000,
                           chromosomes = NULL,
                           chr_labels = NULL,
                           y_metric = "p",
                           y_limit = NULL,
                           y_truncate = NULL,
                           title = NULL) {
  .manhattan_plot(
    data = data,
    chr = chr,
    bp = bp,
    p = p,
    snp = snp,
    colors = colors,
    point_size = point_size,
    alpha = alpha,
    genome_wide = genome_wide,
    suggestive = suggestive,
    threshold_colors = threshold_colors,
    highlight_snps = highlight_snps,
    highlight_color = highlight_color,
    highlight_size = highlight_size,
    label_snps = label_snps,
    label_top_n = label_top_n,
    label_column = label_column,
    downsample = downsample,
    downsample_n = downsample_n,
    chromosomes = chromosomes,
    chr_labels = chr_labels,
    y_metric = y_metric,
    y_limit = y_limit,
    y_truncate = y_truncate,
    title = title
  )
}

#' Manhattan plot body; `chr_max` shares chromosome lengths across panels and
#' `y_reverse` draws -log10(p) downwards (bottom panel of a Miami plot)
#' @noRd
.manhattan_plot <- function(data,
                            chr = NULL,
                            bp = NULL,
                            p = NULL,
                            snp = NULL,
                            colors = c("#1A5276", "#76D7C4"),
                            point_size = 0.8,
                            alpha = 1,
                            genome_wide = 5e-8,
                            suggestive = 1e-5,
                            threshold_colors = c("#E74C3C", "#3498DB"),
                            highlight_snps = NULL,
                            highlight_color = "#E74C3C",
                            highlight_size = 2,
                            label_snps = NULL,
                            label_top_n = NULL,
                            label_column = "SNP",
                            downsample = TRUE,
                            downsample_n = 200000,
                            chromosomes = NULL,
                            chr_labels = NULL,
                            y_metric = "p",
                            y_limit = NULL,
                            y_truncate = NULL,
                            title = NULL,
                            chr_max = NULL,
                            y_reverse = FALSE) {

  if (!inherits(data, "gwas_data")) {
    data <- as_gwas_data(data, chr = chr, bp = bp, snp = snp, p = p)
  }

  # copying every row is slow for large data, so subset only when needed
  drawable <- .drawable_p(data)
  if (!all(drawable)) {
    data <- data[drawable, , drop = FALSE]
  }

  if (!is.null(chromosomes)) {
    data <- data[data$CHR %in% chromosomes, , drop = FALSE]
  }

  use_beta_min <- identical(y_metric, "beta_min")

  if (use_beta_min) {
    if (!all(c("BETA", "SE") %in% names(data))) {
      cli_abort("{.arg y_metric = \"beta_min\"} requires BETA and SE columns.")
    }
    data$LOG10P <- abs(data$BETA) - 2 * data$SE
    data <- data[!is.na(data$LOG10P) & data$LOG10P > 0, , drop = FALSE]
    if (nrow(data) == 0) {
      cli_abort("No variants with |BETA| - 2*SE > 0.")
    }
    y_label <- expression("|" * hat(beta) * "| - 2 SE")
  } else {
    data$LOG10P <- .neglog10p(data)
    y_label <- expression(-log[10](italic(p)))
  }

  if (downsample && nrow(data) > downsample_n) {
    keep <- rep(FALSE, nrow(data))
    if ("SNP" %in% names(data)) {
      keep <- data$SNP %in% c(highlight_snps, label_snps)
    }
    if (!is.null(label_top_n)) {
      keep[utils::head(.order_by_p(data), label_top_n)] <- TRUE
    }
    y_plot <- data$LOG10P
    y_lim <- NULL
    if (!is.null(y_truncate)) {
      y_plot <- .truncate_y(data$LOG10P, y_truncate)
    } else if (!is.null(y_limit)) {
      y_lim <- c(0, y_limit)
    }
    n_all <- nrow(data)
    data <- smart_downsample(data, y = y_plot, keep = keep, y_lim = y_lim)
    cli_inform("Drawing {format(nrow(data), big.mark = ',')} of {format(n_all, big.mark = ',')} points; the rest overlap drawn points.")
  }

  data <- add_cumulative_bp(data, chr_max = chr_max)
  chr_info <- attr(data, "chr_info")
  # with shared lengths, every panel spans the same genome
  x_limits <- NULL
  if (!is.null(chr_max)) {
    x_limits <- c(0, max(chr_info$cumstart + chr_info$max_bp))
  }
  data$CHR_F <- factor(data$CHR)

  if (is.null(chr_labels)) {
    chr_labels <- int_to_chr(chr_info$CHR)
  } else if (identical(chr_labels, "odd")) {
    chr_labels <- int_to_chr(chr_info$CHR)
    chr_labels[seq(2, length(chr_labels), by = 2)] <- ""
  }

  y_scale <- if (y_reverse) {
    ggplot2::scale_y_reverse(expand = ggplot2::expansion(mult = c(0.12, 0.02)))
  } else {
    scale_y_continuous(expand = ggplot2::expansion(mult = c(0.02, 0.12)))
  }

  plt <- ggplot(data, aes(x = .data$BP_CUM, y = .data$LOG10P,
                           color = .data$CHR_F)) +
    geom_point(size = point_size, alpha = alpha, shape = 16)

  plt <- plt +
    scale_color_chromosome(colors = colors, chromosomes = chr_info$CHR,
                           guide = "none") +
    scale_x_continuous(
      breaks = chr_info$center,
      labels = chr_labels,
      limits = x_limits,
      expand = c(0.01, 0)
    ) +
    y_scale +
    labs(x = "Chromosome",
         y = y_label,
         title = title) +
    theme_gwas()

  if (!use_beta_min) {
    if (!is.null(genome_wide)) {
      plt <- plt + geom_hline(
        yintercept = -log10(genome_wide),
        linetype = "dashed", color = threshold_colors[1], linewidth = 0.4
      )
    }
    if (!is.null(suggestive)) {
      plt <- plt + geom_hline(
        yintercept = -log10(suggestive),
        linetype = "dotted", color = threshold_colors[2], linewidth = 0.4
      )
    }
  }

  if (!is.null(highlight_snps) && "SNP" %in% names(data)) {
    hl <- data[data$SNP %in% highlight_snps, , drop = FALSE]
    if (nrow(hl) > 0) {
      plt <- plt + geom_point(
        data = hl,
        aes(x = .data$BP_CUM, y = .data$LOG10P),
        color = highlight_color, size = highlight_size, shape = 16,
        inherit.aes = FALSE
      )
    }
  }

  label_data <- NULL
  if (!is.null(label_snps) && "SNP" %in% names(data)) {
    label_data <- data[data$SNP %in% label_snps, , drop = FALSE]
  }
  if (!is.null(label_top_n)) {
    top <- data[.order_by_p(data), , drop = FALSE]
    top <- utils::head(top, label_top_n)
    label_data <- if (is.null(label_data)) top else rbind(label_data, top)
  }

  if (!is.null(label_data) && nrow(label_data) > 0 && label_column %in% names(label_data)) {
    label_data <- label_data[!duplicated(label_data[[label_column]]), , drop = FALSE]
    # push labels up into the empty headroom above the peaks
    # (ylim is on the transformed scale, so negated when y is reversed)
    y_hi <- max(data$LOG10P, na.rm = TRUE)
    label_ylim <- if (y_reverse) c(NA, -y_hi * 1.02) else c(y_hi * 1.02, NA)
    plt <- plt + .snp_repel(
      aes(x = .data$BP_CUM, y = .data$LOG10P, label = .data[[label_column]]),
      data = label_data, direction = "both", ylim = label_ylim
    )
  }

  if (!is.null(y_truncate)) {
    if (length(y_truncate) == 1) {
      # Single value: full scale below the break, everything above compressed
      # into the top band (nothing is dropped).
      break_from <- y_truncate
      resume_at <- y_truncate
    } else {
      break_from <- y_truncate[1]
      resume_at <- y_truncate[2]
    }

    max_val <- max(data$LOG10P, na.rm = TRUE)
    max_label <- ceiling(max_val / 10) * 10
    top_height <- break_from * 0.25
    gap <- top_height * 0.15

    data$LOG10P_plot <- .truncate_y(data$LOG10P, y_truncate, max_val)
    data <- data[!is.na(data$LOG10P_plot), , drop = FALSE]

    y_top <- break_from + top_height * 1.15

    breaks_below <- scales::breaks_pretty(n = 4)(c(0, break_from))
    breaks_below <- breaks_below[breaks_below < break_from]
    breaks_above_real <- max_label
    above_range <- max(max_val - resume_at, 1)
    breaks_above_plot <- break_from + gap +
      (breaks_above_real - resume_at) / above_range * (top_height - gap)
    all_breaks_real <- c(breaks_below, breaks_above_real)
    all_breaks_plot <- c(breaks_below, breaks_above_plot)

    plt <- ggplot(data, aes(x = .data$BP_CUM, y = .data$LOG10P_plot,
                             color = .data$CHR_F)) +
      geom_point(size = point_size, alpha = alpha, shape = 16) +
      scale_color_chromosome(colors = colors, chromosomes = chr_info$CHR,
                             guide = "none") +
      scale_x_continuous(
        breaks = chr_info$center, labels = chr_labels, limits = x_limits,
        expand = c(0.01, 0)
      ) +
      scale_y_continuous(
        breaks = all_breaks_plot, labels = all_breaks_real,
        expand = c(0.02, 0)
      ) +
      labs(x = "Chromosome", y = expression(-log[10](italic(p))), title = title) +
      theme_gwas()

    if (!is.null(genome_wide)) {
      gw_val <- -log10(genome_wide)
      if (gw_val <= break_from) {
        plt <- plt + geom_hline(yintercept = gw_val,
          linetype = "dashed", color = threshold_colors[1], linewidth = 0.4)
      }
    }
    if (!is.null(suggestive)) {
      sug_val <- -log10(suggestive)
      if (sug_val <= break_from) {
        plt <- plt + geom_hline(yintercept = sug_val,
          linetype = "dotted", color = threshold_colors[2], linewidth = 0.4)
      }
    }

    if (!is.null(label_data) && nrow(label_data) > 0 && label_column %in% names(label_data)) {
      label_data$LOG10P_plot <- .truncate_y(label_data$LOG10P, y_truncate, max_val)
      label_data <- label_data[!is.na(label_data$LOG10P_plot), , drop = FALSE]
      label_data <- label_data[!duplicated(label_data[[label_column]]), , drop = FALSE]
      plt <- plt + .snp_repel(
        aes(x = .data$BP_CUM, y = .data$LOG10P_plot, label = .data[[label_column]]),
        data = label_data, direction = "both"
      )
    }

    y_frac_break <- break_from / y_top

    # the white box only hides the axis line; a wider box covered points
    break_grob <- grid::grobTree(
      grid::rectGrob(
        x = grid::unit(0, "npc"),
        y = grid::unit(y_frac_break, "npc"),
        width = grid::unit(2, "mm"),
        height = grid::unit(10, "mm"),
        just = "centre",
        gp = grid::gpar(fill = "white", col = NA)
      ),
      grid::segmentsGrob(
        x0 = grid::unit(0, "npc") - grid::unit(4, "mm"),
        x1 = grid::unit(0, "npc") + grid::unit(4, "mm"),
        y0 = grid::unit(y_frac_break, "npc") + grid::unit(0.5, "mm"),
        y1 = grid::unit(y_frac_break, "npc") + grid::unit(3.5, "mm"),
        gp = grid::gpar(col = "black", lwd = 2.5)
      ),
      grid::segmentsGrob(
        x0 = grid::unit(0, "npc") - grid::unit(4, "mm"),
        x1 = grid::unit(0, "npc") + grid::unit(4, "mm"),
        y0 = grid::unit(y_frac_break, "npc") - grid::unit(3.5, "mm"),
        y1 = grid::unit(y_frac_break, "npc") - grid::unit(0.5, "mm"),
        gp = grid::gpar(col = "black", lwd = 2.5)
      )
    )

    plt <- plt +
      coord_cartesian(ylim = c(0, y_top), clip = "off") +
      annotation_custom(break_grob)
  } else if (!is.null(y_limit)) {
    plt <- plt + coord_cartesian(ylim = c(0, y_limit), clip = "off")
  } else {
    # let labels pushed into the headroom render even in short panels
    plt <- plt + coord_cartesian(clip = "off")
  }

  plt
}

#' Plot position of -log10(p) values on a broken y-axis (see `y_truncate`)
#'
#' Values up to the break keep their scale, values from the resume point up
#' are compressed into the band above the break, and values in the cut-out
#' range become NA.
#' @noRd
.truncate_y <- function(y, y_truncate, max_val = max(y, na.rm = TRUE)) {
  break_from <- y_truncate[1]
  resume_at <- y_truncate[length(y_truncate)]
  top_height <- break_from * 0.25
  gap <- top_height * 0.15
  above_range <- max(max_val - resume_at, 1)
  below <- which(y <= break_from)
  above <- if (resume_at > break_from) which(y >= resume_at) else which(y > break_from)
  out <- rep(NA_real_, length(y))
  out[below] <- y[below]
  out[above] <- break_from + gap + (y[above] - resume_at) / above_range * (top_height - gap)
  out
}

#' Miami plot (mirrored Manhattan)
#'
#' Create a Miami plot showing two GWAS results as mirrored Manhattan plots.
#' The top panel shows one study with -log10(p) going up, and the bottom
#' panel shows another study with -log10(p) going down.
#'
#' @param top A `gwas_data` object or data.frame for the top panel.
#' @param bottom A `gwas_data` object or data.frame for the bottom panel.
#' @param chr,bp,p,snp Column name overrides.
#' @param colors Two-color vector for alternating chromosomes.
#' @param genome_wide Genome-wide significance threshold.
#' @param suggestive Suggestive significance threshold.
#' @param top_highlight,bottom_highlight SNP IDs to highlight in each panel.
#' @param top_label,bottom_label SNP IDs to label in each panel.
#' @param top_title,bottom_title Y-axis titles for each panel.
#' @param downsample Thin overlapping points in each panel (see
#'   [manhattan_plot()]).
#' @param downsample_n Thin a panel only when it has more than this many
#'   points.
#' @param title Overall plot title.
#' @return A patchwork composition of the two panels; add a theme to both
#'   with `&`.
#' @export
#' @examples
#' data(example_gwas, package = "ggwas")
#'
#' # Discovery vs replication
#' miami_plot(example_gwas, example_gwas,
#'   top_title = "Discovery", bottom_title = "Replication")
#'
#' # Different colors
#' miami_plot(example_gwas, example_gwas,
#'   colors = gwas_palette("nature"),
#'   top_title = "Study 1", bottom_title = "Study 2")
miami_plot <- function(top, bottom,
                       chr = NULL,
                       bp = NULL,
                       p = NULL,
                       snp = NULL,
                       colors = c("#1A5276", "#76D7C4"),
                       genome_wide = 5e-8,
                       suggestive = 1e-5,
                       top_highlight = NULL,
                       bottom_highlight = NULL,
                       top_label = NULL,
                       bottom_label = NULL,
                       top_title = NULL,
                       bottom_title = NULL,
                       downsample = TRUE,
                       downsample_n = 200000,
                       title = NULL) {

  if (!inherits(top, "gwas_data")) {
    top <- as_gwas_data(top, chr = chr, bp = bp, snp = snp, p = p)
  }
  if (!inherits(bottom, "gwas_data")) {
    bottom <- as_gwas_data(bottom, chr = chr, bp = bp, snp = snp, p = p)
  }

  # one set of chromosome offsets, so a variant sits at the same x in both
  bp_all <- c(top$BP[.drawable_p(top)], bottom$BP[.drawable_p(bottom)])
  chr_all <- c(top$CHR[.drawable_p(top)], bottom$CHR[.drawable_p(bottom)])
  chr_max <- tapply(bp_all, chr_all, max)

  p_top <- .manhattan_plot(
    top,
    colors = colors,
    genome_wide = genome_wide,
    suggestive = suggestive,
    highlight_snps = top_highlight,
    label_snps = top_label,
    downsample = downsample,
    downsample_n = downsample_n,
    chr_max = chr_max
  ) +
    labs(x = NULL, y = top_title %||% expression(-log[10](italic(p)))) +
    # hidden through the guide, so a theme added later with & keeps them hidden
    ggplot2::guides(x = ggplot2::guide_axis(theme = ggplot2::theme(
      axis.text.x.bottom = element_blank())))

  p_bottom <- .manhattan_plot(
    bottom,
    colors = colors,
    genome_wide = genome_wide,
    suggestive = suggestive,
    highlight_snps = bottom_highlight,
    label_snps = bottom_label,
    downsample = downsample,
    downsample_n = downsample_n,
    chr_max = chr_max,
    y_reverse = TRUE
  ) +
    labs(y = bottom_title %||% expression(-log[10](italic(p))))

  combined <- patchwork::wrap_plots(p_top, p_bottom, ncol = 1)
  if (!is.null(title)) {
    combined <- combined + patchwork::plot_annotation(title = title)
  }
  combined
}

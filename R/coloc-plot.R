#' Colocalization locus plot
#'
#' Two association signals on a shared genomic coordinate axis. This is the
#' standard way to visually assess whether a GWAS signal and an eQTL
#' (or two GWAS traits) share the same causal variant.
#'
#' @param gwas1 First dataset (e.g., GWAS). A `gwas_data` or data.frame.
#' @param gwas2 Second dataset (e.g., eQTL). Same format.
#' @param chr,bp,p,snp Column name overrides (applied to both datasets).
#' @param region The region to plot: a [GenomicRanges::GRanges] of length 1,
#'   or a string such as `"chr1:1000000-30000000"`. Not needed when
#'   `lead_snp` is given.
#' @param lead_snp SNP ID to center on (± flank).
#' @param flank Flank size in bp around lead_snp.
#' @param ld Named numeric vector of LD r² values (optional).
#' @param ld_colors Colors for LD bins.
#' @param top_title Label for the top panel.
#' @param bottom_title Label for the bottom panel.
#' @param highlight_snps SNP IDs to ring in red in both panels.
#' @param point_size Point size.
#' @param title Overall title.
#' @return A patchwork composition of two locus plots; add a theme to both
#'   with `&`.
#' @export
#' @examples
#' data(example_gwas)
#' gwas2 <- example_gwas
#' gwas2$P <- runif(nrow(gwas2))^2
#' coloc_plot(example_gwas, gwas2,
#'            region = "chr1:1000000-30000000",
#'            top_title = "GWAS", bottom_title = "eQTL")
coloc_plot <- function(gwas1,
                       gwas2,
                       chr = NULL,
                       bp = NULL,
                       p = NULL,
                       snp = NULL,
                       region = NULL,
                       lead_snp = NULL,
                       flank = 500000,
                       ld = NULL,
                       ld_colors = c("#2166AC", "#67A9CF", "#78C679",
                                     "#F4A582", "#D73027"),
                       top_title = "Trait 1",
                       bottom_title = "Trait 2",
                       highlight_snps = NULL,
                       point_size = 2,
                       title = NULL) {

  if (!inherits(gwas1, "gwas_data")) {
    gwas1 <- as_gwas_data(gwas1, chr = chr, bp = bp, snp = snp, p = p)
  }
  if (!inherits(gwas2, "gwas_data")) {
    gwas2 <- as_gwas_data(gwas2, chr = chr, bp = bp, snp = snp, p = p)
  }

  region <- .resolve_region(gwas1, region, lead_snp, flank)$gr

  # lead_snp overrides region in locus_plot(), so it needs the same flank
  p_top <- locus_plot(gwas1, region = region,
                      ld = ld, ld_colors = ld_colors, lead_snp = lead_snp,
                      flank = flank, point_size = point_size) +
    labs(y = expression(-log[10](italic(p))),
         title = top_title, x = NULL) +
    # hidden through the guide, so a theme added later with & keeps them hidden
    ggplot2::guides(x = ggplot2::guide_axis(theme = ggplot2::theme(
      axis.text.x.bottom = element_blank(), axis.ticks.x.bottom = element_blank())))

  p_bottom <- locus_plot(gwas2, region = region,
                         ld = ld, ld_colors = ld_colors,
                         point_size = point_size) +
    labs(y = expression(-log[10](italic(p))),
         title = bottom_title)

  if (!is.null(highlight_snps)) {
    p_top <- .coloc_highlight(p_top, highlight_snps, point_size)
    p_bottom <- .coloc_highlight(p_bottom, highlight_snps, point_size)
  }

  combined <- patchwork::wrap_plots(p_top, p_bottom, ncol = 1, heights = c(1, 1))
  if (!is.null(title)) {
    combined <- combined + patchwork::plot_annotation(title = title)
  }
  combined
}

#' Ring the highlighted SNPs of one coloc_plot() panel
#' @noRd
.coloc_highlight <- function(plt, snps, point_size) {
  d <- plt$data
  if (!"SNP" %in% names(d)) return(plt)
  hl <- d[d$SNP %in% snps, , drop = FALSE]
  if (nrow(hl) == 0) return(plt)
  plt + geom_point(
    data = hl,
    aes(x = .data$BP / 1e6, y = .data$LOG10P),
    shape = 21, size = point_size * 2, stroke = 1,
    color = "#E74C3C", fill = NA,
    inherit.aes = FALSE
  )
}

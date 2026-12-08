#' Extract top hits from GWAS results
#'
#' Identifies independent significant loci using window-based clumping,
#' optionally annotates with nearest gene, and returns a publication-ready
#' table.
#'
#' @param data A `gwas_data` object or data.frame.
#' @param p_threshold Significance threshold for lead SNPs.
#' @param clump_window Window size in bp for clumping. Only the most
#'   significant SNP within each window is retained.
#' @param genes Optional gene models as a [GenomicRanges::GRanges], `TxDb` or
#'   `EnsDb` object. If provided, the nearest gene is added (see
#'   [annotate_genes()]).
#' @param max_gene_distance Maximum distance (bp) to the nearest gene.
#' @param cytobands Optional cytogenetic bands as a [GenomicRanges::GRanges]
#'   with the band name in a `name` column (e.g. `p36.33`, as in the UCSC
#'   `cytoBand` table). If provided, the band of each hit is added.
#' @param n Maximum number of hits to return.
#' @return A data.frame with columns: SNP, CHR, BP, P, BETA, SE,
#'   cytoband (if cytobands provided), nearest_gene and gene_distance (if
#'   genes provided).
#' @export
#' @examples
#' data(example_gwas)
#' top_hits(example_gwas, p_threshold = 0.001, n = 10)
#'
#' # Bands from a cytoband table (here two made-up bands on chr1)
#' bands <- GenomicRanges::GRanges(c("chr1:1-125000000", "chr1:125000001-248956422"),
#'                                 name = c("p1", "q1"))
#' top_hits(example_gwas, p_threshold = 0.001, n = 10, cytobands = bands)
top_hits <- function(data,
                     p_threshold = 5e-8,
                     clump_window = 1e6,
                     genes = NULL,
                     max_gene_distance = 500000,
                     n = 20,
                     cytobands = NULL) {

  if (!is.null(genes)) .check_genes(genes)
  if (!is.null(cytobands)) {
    if (!methods::is(cytobands, "GRanges")) .abort_not_granges("cytobands", cytobands)
    if (!"name" %in% names(S4Vectors::mcols(cytobands))) {
      cli_abort("{.arg cytobands} needs a {.field name} column with the band names.")
    }
  }
  if (!inherits(data, "gwas_data")) {
    data <- as_gwas_data(data)
  }

  sig <- data[!is.na(data$P) & data$P < p_threshold, , drop = FALSE]

  if (nrow(sig) == 0) {
    cli_inform("No variants below p < {p_threshold}.")
    return(data.frame())
  }

  sig <- sig[!is.na(sig$CHR) & !is.na(sig$BP), , drop = FALSE]
  if (nrow(sig) == 0) return(data.frame())

  sig <- sig[.order_by_p(sig), , drop = FALSE]
  sig <- .clump_snps(sig, window = clump_window)
  sig <- utils::head(sig, n)

  out_cols <- intersect(
    c("SNP", "CHR", "BP", "P", "BETA", "SE", "AF"),
    names(sig)
  )
  result <- sig[, out_cols, drop = FALSE]
  p_formatted <- .format_p(sig$P, .neglog10p(sig))

  if (!is.null(cytobands)) {
    result$cytoband <- .lookup_cytoband(result$CHR, result$BP, cytobands)
  }

  if (!is.null(genes)) {
    near <- .nearest_genes(result$CHR, result$BP, genes, max_gene_distance)
    result$nearest_gene <- near$gene
    result$gene_distance <- as.integer(near$distance)
  }

  result$CHR_label <- int_to_chr(result$CHR)
  result$P_formatted <- p_formatted

  rownames(result) <- NULL
  class(result) <- c("gwas_hits", "data.frame")
  result
}

#' Cytoband of each position, e.g. "1p36.33"; NA outside the bands
#' @noRd
.lookup_cytoband <- function(chr, bp, cytobands) {
  bands <- .ranges_to_df(cytobands)
  vapply(seq_along(chr), function(i) {
    hit <- which(bands$chr == chr[i] & bands$start <= bp[i] & bands$end >= bp[i])
    if (length(hit) == 0) return(NA_character_)
    paste0(int_to_chr(chr[i]), bands$name[hit[1]])
  }, character(1))
}

#' @export
print.gwas_hits <- function(x, ...) {
  display <- x[, intersect(
    c("SNP", "CHR_label", "BP", "P_formatted", "BETA", "nearest_gene", "cytoband"),
    names(x)
  ), drop = FALSE]
  names(display)[names(display) == "CHR_label"] <- "CHR"
  names(display)[names(display) == "P_formatted"] <- "P"
  cat(sprintf("=== Top %d GWAS Hits ===\n\n", nrow(display)))
  print.data.frame(display, row.names = FALSE, right = FALSE)
  invisible(x)
}

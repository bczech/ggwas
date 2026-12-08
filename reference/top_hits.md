# Extract top hits from GWAS results

Identifies independent significant loci using window-based clumping,
optionally annotates with nearest gene, and returns a publication-ready
table.

## Usage

``` r
top_hits(
  data,
  p_threshold = 5e-08,
  clump_window = 1e+06,
  genes = NULL,
  max_gene_distance = 5e+05,
  n = 20,
  cytobands = NULL
)
```

## Arguments

- data:

  A `gwas_data` object or data.frame.

- p_threshold:

  Significance threshold for lead SNPs.

- clump_window:

  Window size in bp for clumping. Only the most significant SNP within
  each window is retained.

- genes:

  Optional gene models as a
  [GenomicRanges::GRanges](https://rdrr.io/pkg/GenomicRanges/man/GRanges-class.html),
  `TxDb` or `EnsDb` object. If provided, the nearest gene is added (see
  [`annotate_genes()`](https://bczech.github.io/ggwas/reference/annotate_genes.md)).

- max_gene_distance:

  Maximum distance (bp) to the nearest gene.

- n:

  Maximum number of hits to return.

- cytobands:

  Optional cytogenetic bands as a
  [GenomicRanges::GRanges](https://rdrr.io/pkg/GenomicRanges/man/GRanges-class.html)
  with the band name in a `name` column (e.g. `p36.33`, as in the UCSC
  `cytoBand` table). If provided, the band of each hit is added.

## Value

A data.frame with columns: SNP, CHR, BP, P, BETA, SE, cytoband (if
cytobands provided), nearest_gene and gene_distance (if genes provided).

## Examples

``` r
data(example_gwas)
top_hits(example_gwas, p_threshold = 0.001, n = 10)
#> === Top 10 GWAS Hits ===
#> 
#>  SNP       CHR BP        P        BETA    
#>  rs4551863 10   12347484 1.19e-14 -0.65050
#>  rs6815318 5     8647048 1.67e-14  0.22025
#>  rs7084233 9    67050634 2.21e-14  0.09187
#>  rs3834775 11   55974589 3.20e-14 -0.44376
#>  rs7664467 1   243745976 1.13e-13  0.27479
#>  rs5643433 12   25442148 1.27e-13  0.37069
#>  rs8682426 8    82835070 6.14e-12  0.31901
#>  rs5807931 1    32792647 2.75e-11  0.14800
#>  rs4355535 14   80736074 7.20e-11 -0.02754
#>  rs8870315 2   123129235 7.36e-11  0.09318

# Bands from a cytoband table (here two made-up bands on chr1)
bands <- GenomicRanges::GRanges(c("chr1:1-125000000", "chr1:125000001-248956422"),
                                name = c("p1", "q1"))
top_hits(example_gwas, p_threshold = 0.001, n = 10, cytobands = bands)
#> === Top 10 GWAS Hits ===
#> 
#>  SNP       CHR BP        P        BETA     cytoband
#>  rs4551863 10   12347484 1.19e-14 -0.65050 <NA>    
#>  rs6815318 5     8647048 1.67e-14  0.22025 <NA>    
#>  rs7084233 9    67050634 2.21e-14  0.09187 <NA>    
#>  rs3834775 11   55974589 3.20e-14 -0.44376 <NA>    
#>  rs7664467 1   243745976 1.13e-13  0.27479 1q1     
#>  rs5643433 12   25442148 1.27e-13  0.37069 <NA>    
#>  rs8682426 8    82835070 6.14e-12  0.31901 <NA>    
#>  rs5807931 1    32792647 2.75e-11  0.14800 1p1     
#>  rs4355535 14   80736074 7.20e-11 -0.02754 <NA>    
#>  rs8870315 2   123129235 7.36e-11  0.09318 <NA>    
```

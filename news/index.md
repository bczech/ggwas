# Changelog

## ggwas 0.99.17

- The break mark of `y_truncate` no longer hides points near the left
  edge of the panel; its white box now covers only the axis line.
- [`gene_track()`](https://bczech.github.io/ggwas/reference/gene_track.md)
  keeps its row numbers hidden when a complete theme is added,
  e.g. `locus_plot(genes = ) & theme_nature()`.
- [`finemapping_plot()`](https://bczech.github.io/ggwas/reference/finemapping_plot.md)
  has ten default credible-set colours instead of five, so up to ten
  sets no longer get interpolated, look-alike colours.
- [`locus_plot()`](https://bczech.github.io/ggwas/reference/locus_plot.md)
  draws variants missing from `ld` in grey (“no r2”). They used to get
  r2 = 0 and the colour of the lowest LD bin.
- [`multitrait_manhattan()`](https://bczech.github.io/ggwas/reference/multitrait_manhattan.md)
  accepts traits with different optional columns, e.g. one with allele
  frequencies and one without. It used to stop.
- [`trumpet_plot()`](https://bczech.github.io/ggwas/reference/trumpet_plot.md)
  power curves are smooth at low allele frequencies. They were computed
  on a linear MAF grid and showed a kink on the log axis.
- [`genetic_correlation()`](https://bczech.github.io/ggwas/reference/genetic_correlation.md)
  without the diagonal no longer draws an empty first row and last
  column, and its x labels stay rotated when a complete theme such as
  [`theme_nature()`](https://bczech.github.io/ggwas/reference/journal_themes.md)
  is added.
- [`phewas_plot()`](https://bczech.github.io/ggwas/reference/phewas_plot.md)
  keeps `category_label_angle` when a complete theme is added; the
  category names used to overlap.
- The
  [`effect_compare_plot()`](https://bczech.github.io/ggwas/reference/effect_compare_plot.md)
  legend lists only the classes that are drawn. An unused “ns” used to
  appear without a key.
- [`multitrait_manhattan()`](https://bczech.github.io/ggwas/reference/multitrait_manhattan.md)
  legend keys are drawn at size 3 instead of the point size, so the
  trait colours can be told apart.
- The
  [`gwas_summary()`](https://bczech.github.io/ggwas/reference/gwas_summary.md)
  top-hits table lists one variant per locus (lowest p within 1 Mb), as
  [`top_hits()`](https://bczech.github.io/ggwas/reference/top_hits.md)
  does. It used to repeat variants of the strongest locus.
- [`coloc_plot()`](https://bczech.github.io/ggwas/reference/coloc_plot.md)
  with `lead_snp` and `flank` shows the same window in both panels. The
  top panel used the default 500 kb flank.
- The top panels of
  [`coloc_plot()`](https://bczech.github.io/ggwas/reference/coloc_plot.md)
  and
  [`miami_plot()`](https://bczech.github.io/ggwas/reference/miami_plot.md)
  keep their x labels hidden when a complete theme is added with `&`;
  they used to repeat the labels of the bottom panel.
- [`gene_track()`](https://bczech.github.io/ggwas/reference/gene_track.md)
  keeps each gene name over its gene unless it would overlap another
  name, and places the names with a fixed seed, so a locus plot looks
  the same every time it is drawn. Names used to move to a random side
  and could end up on top of a neighbour.
- Manhattan and other genome-wide plots are built faster:
  [`theme_gwas()`](https://bczech.github.io/ggwas/reference/theme_gwas.md)
  reuses its theme, chromosome labels are converted once per chromosome,
  and
  [`manhattan_plot()`](https://bczech.github.io/ggwas/reference/manhattan_plot.md)
  copies rows only when it drops some. The plots themselves are
  unchanged.

## ggwas 0.99.16

- Downsampling no longer drops the background. It used to keep every
  variant with p \< 0.001 and fill the rest of `downsample_n` with
  others, so when more than `downsample_n` variants had p \< 0.001
  (e.g. 260,000 in the GIANT height GWAS) no other variant was drawn.
  Points are now thinned on a 2,000 by 1,000 grid in plot coordinates,
  one per cell, so only points hidden under drawn ones are skipped. The
  grid follows `y_truncate`, `y_limit` and `y_metric = "beta_min"`. The
  top `label_top_n` SNPs and, in
  [`multitrait_manhattan()`](https://bczech.github.io/ggwas/reference/multitrait_manhattan.md),
  variants significant in two or more traits are always kept.
  [`qq_plot()`](https://bczech.github.io/ggwas/reference/qq_plot.md)
  thins the same way instead of sampling at random.
- `withr` is no longer a dependency.

## ggwas 0.99.15

- [`top_hits()`](https://bczech.github.io/ggwas/reference/top_hits.md)
  takes cytobands from a new `cytobands` argument (a `GRanges` of bands,
  e.g. the UCSC `cytoBand` table). The `cytoband` column was a guess
  from the position and named bands that do not exist, so it is now
  added only when bands are given.
- [`effect_compare_plot()`](https://bczech.github.io/ggwas/reference/effect_compare_plot.md)
  aligns the effects of the second study to the alleles of the first,
  flipping the sign for swapped alleles and dropping variants whose
  alleles differ. A SNP listed more than once keeps its most significant
  row instead of multiplying the matches. New `a1` and `a2` arguments
  name the allele columns.
- [`pvalue_heatmap()`](https://bczech.github.io/ggwas/reference/pvalue_heatmap.md)
  leaves bins without variants empty and draws them in `na_color`.
  Before, they were filled with 0 and looked like p = 1.
- [`print()`](https://rdrr.io/r/base/print.html) and
  [`summary()`](https://rdrr.io/r/base/summary.html) of a column subset
  of a `gwas_data` object without `CHR` or `P` fall back to the
  data.frame methods instead of failing.

## ggwas 0.99.14

- [`genetic_correlation()`](https://bczech.github.io/ggwas/reference/genetic_correlation.md)
  shows each pair of traits once in the lower triangle and keeps every
  diagonal cell. Before, the mask cut along the wrong diagonal, so some
  pairs were drawn twice and others not at all
  ([\#10](https://github.com/bczech/ggwas/issues/10), thanks to
  Chen-Yang Su).
- [`genetic_correlation()`](https://bczech.github.io/ggwas/reference/genetic_correlation.md)
  reads factor `trait1`/`trait2` columns by name, and
  [`locus_plot()`](https://bczech.github.io/ggwas/reference/locus_plot.md)
  matches `ld` to factor SNP IDs by name. Before, both used the factor
  codes and put values on the wrong cells or points.
- [`highlight_regions()`](https://bczech.github.io/ggwas/reference/highlight_regions.md)
  draws regions at their real positions on the Manhattan plot, also with
  `chr_labels = "odd"`.
- [`pvalue_heatmap()`](https://bczech.github.io/ggwas/reference/pvalue_heatmap.md)
  keeps bins past the hg38 chromosome ends, so hits there (e.g. hg19 or
  non-human data) are no longer dropped.
- `snp_density(style = "points")` keeps the rows of chromosomes removed
  by `downsample_n`, so centromeres and outlines stay on their
  chromosomes.
- [`qq_plot()`](https://bczech.github.io/ggwas/reference/qq_plot.md)
  with `group` uses the `p` column instead of `P`.
- [`finemapping_plot()`](https://bczech.github.io/ggwas/reference/finemapping_plot.md)
  colors all credible sets when there are more sets than `set_colors`.
- [`miami_plot()`](https://bczech.github.io/ggwas/reference/miami_plot.md)
  uses one set of chromosome offsets and x limits for both panels, so a
  variant sits at the same x in each. `bottom_highlight` and
  `bottom_label` are now drawn.
- [`circular_manhattan()`](https://bczech.github.io/ggwas/reference/circular_manhattan.md)
  with several datasets uses the same chromosome angles in every ring.
- [`locus_plot()`](https://bczech.github.io/ggwas/reference/locus_plot.md)
  spans the whole region on the x axis, so the gene track and the
  [`coloc_plot()`](https://bczech.github.io/ggwas/reference/coloc_plot.md)
  panels line up.
  [`coloc_plot()`](https://bczech.github.io/ggwas/reference/coloc_plot.md)
  now rings `highlight_snps` in both panels.

## ggwas 0.99.13

- P-values below the double range (about 1e-323), which R stores as 0,
  keep their exact -log10(p) in a `LOG10P` column. It is taken from a
  -log10(p) column, from p-values read as text (e.g. `1e-400`) or from a
  `LOG10P` column next to `P`, and all plots,
  [`top_hits()`](https://bczech.github.io/ggwas/reference/top_hits.md)
  and [`print()`](https://rdrr.io/r/base/print.html) use it. Before,
  these variants were dropped from the plots
  ([\#2](https://github.com/bczech/ggwas/issues/2)).
- [`manhattan_genes()`](https://bczech.github.io/ggwas/reference/manhattan_genes.md)
  takes gene labels from the plotted points, so labels sit on their
  peaks also with `chromosomes`, `y_truncate` and
  `y_metric = "beta_min"`, and labels of chromosomes that are not shown
  are dropped. Labels use a fixed seed and no overlap limit, so every
  run shows the same set
  ([\#3](https://github.com/bczech/ggwas/issues/3)).

## ggwas 0.99.12

- Examples and the vignette show how to get a `Seqinfo` from NCBI or
  UCSC by assembly name, and the hg38 example takes chromosome lengths
  from a `TxDb`.
- The chicken example in
  [`set_sex_chr_map()`](https://bczech.github.io/ggwas/reference/set_sex_chr_map.md)
  uses the GRCg6a chromosomes.

## ggwas 0.99.11

Changes from the Bioconductor review. They break the API of the
functions listed below.

- Gene models are now `GRanges`, `TxDb` or `EnsDb` objects in
  [`gene_track()`](https://bczech.github.io/ggwas/reference/gene_track.md),
  [`locus_plot()`](https://bczech.github.io/ggwas/reference/locus_plot.md),
  [`annotate_genes()`](https://bczech.github.io/ggwas/reference/annotate_genes.md),
  [`manhattan_genes()`](https://bczech.github.io/ggwas/reference/manhattan_genes.md),
  [`top_hits()`](https://bczech.github.io/ggwas/reference/top_hits.md)
  and
  [`annotate_positions()`](https://bczech.github.io/ggwas/reference/annotate_positions.md).
  A data.frame is no longer accepted.
- Annotation regions in
  [`enrichment_manhattan()`](https://bczech.github.io/ggwas/reference/enrichment_manhattan.md)
  and
  [`highlight_regions()`](https://bczech.github.io/ggwas/reference/highlight_regions.md)
  are now `GRanges` (or a named `GRangesList`), and overlaps use
  [`GenomicRanges::findOverlaps()`](https://rdrr.io/pkg/IRanges/man/findOverlaps-methods.html).
- [`gene_track()`](https://bczech.github.io/ggwas/reference/gene_track.md),
  [`locus_plot()`](https://bczech.github.io/ggwas/reference/locus_plot.md),
  [`coloc_plot()`](https://bczech.github.io/ggwas/reference/coloc_plot.md)
  and
  [`finemapping_plot()`](https://bczech.github.io/ggwas/reference/finemapping_plot.md)
  take one `region` (a `GRanges` or a `"chr:start-end"` string) instead
  of `region_chr`, `region_start` and `region_end`.
  [`gene_track()`](https://bczech.github.io/ggwas/reference/gene_track.md)
  takes exons as a `GRangesList` from
  [`exonsBy()`](https://rdrr.io/pkg/GenomicFeatures/man/transcriptsBy.html),
  or `exons = TRUE` with a `TxDb`/`EnsDb`.
- The nearest gene is found with
  [`GenomicRanges::distanceToNearest()`](https://rdrr.io/pkg/IRanges/man/nearest-methods.html),
  so the distance is now measured to the gene body (0 inside a gene),
  not to its midpoint.
- [`snp_density()`](https://bczech.github.io/ggwas/reference/snp_density.md)
  and
  [`density_signal_plot()`](https://bczech.github.io/ggwas/reference/density_signal_plot.md)
  take chromosome lengths from a `Seqinfo` (`seqinfo =`) and
  [`snp_density()`](https://bczech.github.io/ggwas/reference/snp_density.md)
  takes centromeres as `GRanges` (`centromeres =`).
- [`set_sex_chr_map()`](https://bczech.github.io/ggwas/reference/set_sex_chr_map.md)
  accepts a `Seqinfo` and numbers X, Y, Z, W and MT from it.
  `set_sex_chr_map(NULL)` now really turns the mapping off.
- [`annotate_positions()`](https://bczech.github.io/ggwas/reference/annotate_positions.md)
  takes an `annotation` object and returns a `GRanges`;
  [`value_manhattan()`](https://bczech.github.io/ggwas/reference/value_manhattan.md)
  takes `annotation =` and also accepts a `GRanges`.
- Remove `read_gtf()` (use `rtracklayer::import()`), `gene_annotation()`
  and the bundled gene tables (use `TxDb`/`EnsDb` packages), and
  `chr_info_human()`, `chr_info_mouse()`, `chr_info_cattle()` and
  `chr_info_ucsc()` (use `Seqinfo`).
- Fix
  [`manhattan_genes()`](https://bczech.github.io/ggwas/reference/manhattan_genes.md)
  placing gene labels over the wrong chromosomes when only some
  chromosomes have labelled peaks.
- [`summary()`](https://rdrr.io/r/base/summary.html) of a `gwas_data`
  object now returns a summary object with its own print method.
- Set `LazyData: false`, depend on R \>= 4.6.0, add
  `BiocType: Software`, and drop `inst/CITATION` (Bioconductor generates
  the citation).

## ggwas 0.99.10

- Add
  [`value_manhattan()`](https://bczech.github.io/ggwas/reference/value_manhattan.md)
  to plot any per-feature value (rankings, effect sizes, scores) along
  the genome in Manhattan style.
- Add
  [`annotate_positions()`](https://bczech.github.io/ggwas/reference/annotate_positions.md)
  to map Ensembl gene IDs or symbols to genome coordinates from a GTF,
  bundled data, biomaRt, or an EnsDb.
- [`value_manhattan()`](https://bczech.github.io/ggwas/reference/value_manhattan.md)
  can look up coordinates from a gene-ID column directly via `annotate`
  and `id`.
- Bundled gene annotations now include an Ensembl `gene_id` column.

## ggwas 0.99.9

- Chromosome colours now follow the chromosomes present in the data
  instead of assuming the human set of 26. Manhattan, Miami and volcano
  plots of non-human genomes (for example cattle, with 29 autosomes
  plus X) no longer leave the extra chromosomes uncoloured.
  [`scale_color_chromosome()`](https://bczech.github.io/ggwas/reference/scale_color_chromosome.md),
  [`scale_fill_chromosome()`](https://bczech.github.io/ggwas/reference/scale_color_chromosome.md),
  [`scale_color_gwas()`](https://bczech.github.io/ggwas/reference/scale_color_gwas.md)
  and
  [`scale_fill_gwas()`](https://bczech.github.io/ggwas/reference/scale_color_gwas.md)
  gain a `chromosomes` argument for the same reason.

## ggwas 0.99.8

- Point labels now sit in the empty part of the plot with a connector
  line down to the variant, instead of landing on the points. Manhattan
  labels go into the headroom above the peaks; trumpet and volcano
  labels move off the dense band

## ggwas 0.99.7

- SNP and gene labels across all plots now share one repel style, so
  they spread out, always keep a connector line, and stay off the points
- Manhattan plots leave headroom at the top, giving top-hit labels room
  to sit
- The summary dashboard top-hits table no longer clips its bottom rows

## ggwas 0.99.6

- [`manhattan_plot()`](https://bczech.github.io/ggwas/reference/manhattan_plot.md)
  with a single `y_truncate` value now keeps the peaks above the break
  and compresses them, instead of dropping everything up to the top
- The summary dashboard top-hits table shows the base-pair position
  again (it was printing `NULL`)

## ggwas 0.99.5

- [`trumpet_plot()`](https://bczech.github.io/ggwas/reference/trumpet_plot.md),
  [`forest_plot()`](https://bczech.github.io/ggwas/reference/forest_plot.md)
  and
  [`effect_compare_plot()`](https://bczech.github.io/ggwas/reference/effect_compare_plot.md)
  match column names case-insensitively, like
  [`as_gwas_data()`](https://bczech.github.io/ggwas/reference/as_gwas_data.md)

## ggwas 0.99.4

- Column auto-detection is now case-insensitive, so lowercase headers
  (`pos`, `#chrom`, `alt`, …) are recognized
- `-log10(p)` columns (`LOG10P`, `neg_log_pvalue`, …) are auto-detected
  and back-transformed
- Fixed a crash when more than one required column could not be
  detected; the error now lists the missing columns

## ggwas 0.99.3

- Added GRanges interoperability:
  [`as_granges()`](https://bczech.github.io/ggwas/reference/as_granges.md)
  exports results to a Bioconductor GRanges, and
  [`as_gwas_data()`](https://bczech.github.io/ggwas/reference/as_gwas_data.md)
  now accepts GRanges input
- Added
  [`trumpet_plot()`](https://bczech.github.io/ggwas/reference/trumpet_plot.md):
  effect size versus minor allele frequency with statistical-power
  contours showing which variants a study can detect
- Added
  [`forest_plot()`](https://bczech.github.io/ggwas/reference/forest_plot.md)
  for effect estimates with confidence intervals across cohorts or lead
  variants
- Added
  [`effect_compare_plot()`](https://bczech.github.io/ggwas/reference/effect_compare_plot.md)
  comparing variant effects between two studies on their shared variants
- Added `gene_annotation()` with bundled protein-coding genes for GRCh37
  and GRCh38, so regional and gene-labelled plots work without a GTF
- [`gene_track()`](https://bczech.github.io/ggwas/reference/gene_track.md)
  now renders full exon structure when given `exon_data`
- Sped up `smart_downsample()` with exponential-key weighted sampling

## ggwas 0.99.2

- Added `y_truncate` parameter for Manhattan plots with broken y-axis,
  showing extreme p-values in a compressed zone above the break
- Added
  [`snp_density()`](https://bczech.github.io/ggwas/reference/snp_density.md)
  with heatmap and points styles for SNP density karyograms with
  centromere markers
- Added
  [`density_signal_plot()`](https://bczech.github.io/ggwas/reference/density_signal_plot.md)
  dual-track comparison of genotyping density vs association signal
- Added `chr_info_human()`, `chr_info_mouse()`, `chr_info_cattle()` for
  built-in chromosome data, and `chr_info_ucsc()` for any UCSC assembly
- Used Greek letter on axis labels in volcano and architecture plots
- Reversed color scale in heatmaps (dark = high values)
- Filled empty bins in
  [`pvalue_heatmap()`](https://bczech.github.io/ggwas/reference/pvalue_heatmap.md)
  to eliminate gaps
- Replaced scattermore with geom_point for correct circle shapes
- Showed legends by default in journal themes
- Reduced overlapping text in genetic correlation and PheWAS plots

## ggwas 0.99.1

- Added PheWAS, colocalization, fine-mapping, genetic correlation, and
  architecture plots
- Added data utilities:
  [`filter_region()`](https://bczech.github.io/ggwas/reference/filter_region.md),
  [`maf_filter()`](https://bczech.github.io/ggwas/reference/maf_filter.md),
  [`merge_gwas()`](https://bczech.github.io/ggwas/reference/merge_gwas.md),
  [`get_loci()`](https://bczech.github.io/ggwas/reference/get_loci.md)
- Added scattermore support for faster rendering of large datasets
- Expanded vignette with interpretation guides for all plot types
- Added Zenodo DOI
- Fixed integer overflow in cumulative BP calculation
- Fixed NA handling in
  [`highlight_regions()`](https://bczech.github.io/ggwas/reference/highlight_regions.md)

## ggwas 0.99.0

Initial Bioconductor pre-release.

### Plot types

- Manhattan plot with smart downsampling, highlighting, and labeling
- QQ plot with confidence bands, genomic inflation factor, and
  stratification
- Miami plot for two-study comparison
- Locus zoom plot with LD coloring and gene track support
- Genome-wide p-value heatmap (novel)
- Effect-size volcano plot (novel)
- Circular Manhattan with multi-ring support (novel)
- Enrichment Manhattan with functional annotation overlays (novel)
- Multi-trait Manhattan with pleiotropy detection (novel)
- Summary dashboard with automatic panel tags (novel)

### Gene annotation

- [`manhattan_genes()`](https://bczech.github.io/ggwas/reference/manhattan_genes.md)
  for labeling peaks with gene names
- [`annotate_genes()`](https://bczech.github.io/ggwas/reference/annotate_genes.md)
  for nearest-gene mapping
- [`top_hits()`](https://bczech.github.io/ggwas/reference/top_hits.md)
  with clumping and cytoband estimation
- [`highlight_regions()`](https://bczech.github.io/ggwas/reference/highlight_regions.md)
  for marking genomic regions
- Arrow-style annotations

### Themes and palettes

- Journal themes: Nature, Science, Cell, PLOS, presentation, poster
- 14 color palettes, with a colorblind-safe default for chromosome
  colors
- Publication presets via
  [`gwas_preset()`](https://bczech.github.io/ggwas/reference/gwas_preset.md)

### Data I/O

- Readers for PLINK, REGENIE, GCTA, GEMMA, and generic formats
- Automatic column name detection
- [`as_gwas_data()`](https://bczech.github.io/ggwas/reference/as_gwas_data.md)
  constructor with validation

test_that("coloc_plot returns two stacked locus plots", {
  df1 <- data.frame(
    CHR = rep(1, 100), BP = seq(1e6, 50e6, length.out = 100),
    P = runif(100), SNP = paste0("rs", 1:100)
  )
  df2 <- df1
  df2$P <- runif(100)^2
  plt <- coloc_plot(df1, df2, region = "chr1:1000000-50000000")
  expect_s3_class(plt, "patchwork")
  expect_length(plt$patches$plots, 1L)
})

test_that("coloc_plot accepts titles and a lead SNP", {
  plt <- coloc_plot(example_gwas, example_gwas,
    region = GenomicRanges::GRanges("chr1:1000000-50000000"),
    top_title = "GWAS", bottom_title = "eQTL")
  expect_s3_class(plt, "patchwork")
  lead <- example_gwas$SNP[which.min(example_gwas$P)]
  expect_s3_class(coloc_plot(example_gwas, example_gwas, lead_snp = lead),
                  "patchwork")
  expect_error(coloc_plot(example_gwas, example_gwas), "region")
})

test_that("coloc_plot aligns panels and rings highlight_snps", {
  d1 <- data.frame(CHR = 1L, BP = c(1.45e6, 1.5e6, 1.9e6), P = c(0.1, 1e-9, 0.1),
                   SNP = c("t1", "rsX", "t3"))
  d2 <- data.frame(CHR = 1L, BP = c(1.1e6, 1.5e6, 1.6e6), P = c(0.1, 1e-6, 0.1),
                   SNP = c("u1", "rsX", "u3"))
  cp <- coloc_plot(d1, d2, region = "chr1:1000000-2000000", highlight_snps = "rsX")
  x_range <- function(p) ggplot2::ggplot_build(p)$layout$panel_params[[1]]$x.range
  expect_equal(x_range(cp[[1]]), x_range(cp[[2]]))
  expect_length(cp[[1]]$layers, 2)
  expect_length(cp[[2]]$layers, 2)
})

test_that("coloc_plot panels share the window set by lead_snp and flank", {
  set.seed(7)
  g <- data.frame(CHR = 1, BP = seq(1e6, 3e6, by = 2000), SNP = NA, P = runif(1001))
  g$SNP <- paste0("rs", seq_len(nrow(g)))
  g$P[501] <- 1e-30
  plt <- coloc_plot(g, g, lead_snp = "rs501", flank = 2e5)
  x_top <- ggplot2::ggplot_build(plt[[1]])$layout$panel_params[[1]]$x.range
  x_bottom <- ggplot2::ggplot_build(plt[[2]])$layout$panel_params[[1]]$x.range
  expect_equal(x_top, x_bottom)
  expect_lt(diff(x_top), 0.5)
})

test_that("coloc_plot top panel keeps its x labels hidden under a theme added with &", {
  g <- data.frame(CHR = 1, BP = seq(1e6, 2e6, by = 5000), P = runif(201))
  g$SNP <- paste0("rs", seq_len(nrow(g)))
  plt <- coloc_plot(g, g, region = "1:1000000-2000000") & theme_nature()
  gt <- ggplot2::ggplotGrob(plt[[1]])
  axis <- gt$grobs[[which(gt$layout$name == "axis-b")]]$children$axis
  expect_false(any(vapply(axis$grobs, inherits, logical(1), what = "titleGrob")))
})

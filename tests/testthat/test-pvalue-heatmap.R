test_that("pvalue_heatmap returns ggplot", {
  df <- data.frame(
    CHR = rep(1:3, each = 100),
    BP = rep(seq(1e6, 1e8, length.out = 100), 3),
    P = runif(300)
  )
  plt <- pvalue_heatmap(df, bin_size = 1e7)
  expect_s3_class(plt, "ggplot")
})

test_that("pvalue_heatmap works with different palettes", {
  plt <- pvalue_heatmap(example_gwas, bin_size = 1e7, palette = "magma")
  expect_s3_class(plt, "ggplot")
  plt2 <- pvalue_heatmap(example_gwas, bin_size = 1e7, palette = "inferno")
  expect_s3_class(plt2, "ggplot")
})

test_that("pvalue_heatmap count_sig mode works", {
  plt <- pvalue_heatmap(example_gwas, bin_size = 1e7, summary_fun = "count_sig")
  expect_s3_class(plt, "ggplot")
})

test_that("pvalue_heatmap works with chromosome subset", {
  plt <- pvalue_heatmap(example_gwas, bin_size = 1e7, chromosomes = 1:5)
  expect_s3_class(plt, "ggplot")
})

test_that("pvalue_heatmap keeps bins past the hg38 chromosome ends", {
  df <- data.frame(CHR = c(1L, 1L, 21L, 21L),
                   BP = c(1e6, 249.1e6, 1e6, 47.5e6),
                   P = c(0.5, 1e-12, 0.5, 1e-20))
  d <- pvalue_heatmap(df, bin_size = 1e6)$data
  expect_equal(as.vector(tapply(d$fill_val, d$CHR, max, na.rm = TRUE)), c(12, 20))
})

test_that("pvalue_heatmap leaves bins without variants empty", {
  df <- data.frame(CHR = 21L, BP = c(1e6, 30e6), P = c(0.5, 1e-6))
  d <- pvalue_heatmap(df, bin_size = 1e6)$data
  expect_true(is.na(d$fill_val[d$bin_mb == 10]))
  expect_equal(d$fill_val[d$bin_mb == 1], -log10(0.5))
})

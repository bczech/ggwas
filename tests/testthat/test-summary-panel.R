test_that("gwas_summary works as expected", {
  df <- data.frame(
    CHR = rep(1:3, each = 100),
    BP = rep(seq(1e6, 100e6, length.out = 100), 3),
    P = runif(300),
    SNP = paste0("rs", 1:300)
  )
  plt <- gwas_summary(df)
  expect_true(inherits(plt, "patchwork") || inherits(plt, "ggplot"))
})

test_that("gwas_summary works with subset of panels", {
  df <- data.frame(
    CHR = rep(1:2, each = 50),
    BP = rep(seq(1e6, 50e6, length.out = 50), 2),
    P = runif(100), SNP = paste0("rs", 1:100)
  )
  plt <- gwas_summary(df, panels = c("manhattan", "qq"))
  expect_true(inherits(plt, "patchwork") || inherits(plt, "ggplot"))
})

test_that("gwas_summary works with tall layout", {
  df <- data.frame(
    CHR = rep(1:2, each = 50),
    BP = rep(seq(1e6, 50e6, length.out = 50), 2),
    P = runif(100), SNP = paste0("rs", 1:100)
  )
  plt <- gwas_summary(df, layout = "tall")
  expect_true(inherits(plt, "patchwork") || inherits(plt, "ggplot"))
})

test_that("gwas_summary works with wide layout", {
  plt <- gwas_summary(example_gwas, layout = "wide")
  expect_true(inherits(plt, "patchwork") || inherits(plt, "ggplot"))
})

test_that("gwas_summary works with custom palette", {
  plt <- gwas_summary(example_gwas, palette = "nature")
  expect_true(inherits(plt, "patchwork") || inherits(plt, "ggplot"))
})

test_that("gwas_summary includes density panel", {
  plt <- gwas_summary(example_gwas, panels = c("manhattan", "density"))
  expect_true(inherits(plt, "patchwork") || inherits(plt, "ggplot"))
})

test_that("gwas_summary includes stats panel", {
  plt <- gwas_summary(example_gwas, panels = c("manhattan", "qq", "stats"))
  expect_true(inherits(plt, "patchwork") || inherits(plt, "ggplot"))
})

test_that("gwas_summary all four panels", {
  plt <- gwas_summary(example_gwas,
    panels = c("manhattan", "qq", "top_hits", "density"))
  expect_true(inherits(plt, "patchwork") || inherits(plt, "ggplot"))
})

test_that("top-hits table keeps a real base-pair position", {
  df <- data.frame(
    CHR = rep(1:2, each = 50),
    BP = rep(seq(1e6, 50e6, length.out = 50), 2),
    P = runif(100, 0.01, 1), SNP = paste0("rs", 1:100)
  )
  df$P[1] <- 1e-30
  tab <- .top_hits_table(as_gwas_data(df), n_top = 5)
  expect_true("BP" %in% names(tab))
  expect_false(any(tab$BP == "NULL"))
})

test_that("top-hits table lists one variant per locus", {
  df <- data.frame(
    CHR = c(1, 1, 1, 2, 2, 3, 3),
    BP = c(1e6, 1.1e6, 1.2e6, 5e6, 9e6, 2e6, 2e6 + 1),
    P = c(1e-50, 1e-49, 1e-48, 1e-20, 1e-10, NA, 0.5),
    SNP = paste0("rs", 1:7)
  )
  gd <- suppressWarnings(as_gwas_data(df))
  tab <- .top_hits_table(gd, n_top = 4)
  expect_equal(tab$SNP, c("rs1", "rs4", "rs5", "rs7"))
  expect_equal(nrow(.top_hits_table(gd, n_top = 0)), 0)
})

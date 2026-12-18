test_that("effect_compare_plot returns a ggplot", {
  data(example_gwas)
  g2 <- example_gwas
  g2$BETA <- g2$BETA + stats::rnorm(nrow(g2), 0, 0.02)
  p <- effect_compare_plot(example_gwas, g2, p_threshold = 1e-3)
  expect_s3_class(p, "ggplot")
})

test_that("effect_compare_plot errors without shared variants", {
  d1 <- data.frame(SNP = paste0("a", 1:3), BETA = rnorm(3), P = runif(3))
  d2 <- data.frame(SNP = paste0("b", 1:3), BETA = rnorm(3), P = runif(3))
  expect_error(effect_compare_plot(d1, d2), "shared")
})

test_that("effect_compare_plot works without SE columns", {
  d1 <- data.frame(SNP = paste0("rs", 1:5), BETA = rnorm(5), P = runif(5))
  d2 <- data.frame(SNP = paste0("rs", 1:5), BETA = rnorm(5), P = runif(5))
  expect_s3_class(effect_compare_plot(d1, d2, show_ci = TRUE), "ggplot")
})

test_that("effect_compare_plot aligns swapped alleles and drops mismatches", {
  d1 <- data.frame(SNP = c("rs1", "rs2", "rs3"), BETA = c(0.2, 0.3, 0.4),
                   P = 1e-9, A1 = c("A", "C", "G"), A2 = c("G", "T", "T"))
  d2 <- data.frame(SNP = c("rs1", "rs2", "rs3"), BETA = c(0.2, -0.3, 0.4),
                   P = 1e-9, A1 = c("A", "T", "C"), A2 = c("G", "C", "A"))
  expect_message(plt <- effect_compare_plot(d1, d2), "alleles differ")
  d <- plt$data
  expect_equal(d$SNP, c("rs1", "rs2"))
  expect_equal(d$b2, c(0.2, 0.3))
  expect_true(all(d$class == "concordant"))
})

test_that("effect_compare_plot keeps one row per duplicated SNP", {
  d1 <- data.frame(SNP = c("rs1", "rs1", "rs2"), BETA = c(0.5, -0.1, 0.2),
                   P = c(1e-9, 0.5, 1e-3))
  d2 <- data.frame(SNP = c("rs1", "rs2"), BETA = c(0.4, 0.2), P = c(1e-8, 1e-3))
  expect_message(plt <- effect_compare_plot(d1, d2), "duplicated")
  d <- plt$data
  expect_equal(nrow(d), 2)
  expect_equal(d$b1[d$SNP == "rs1"], 0.5)
})

test_that("effect_compare_plot legend lists only the classes that are drawn", {
  d1 <- data.frame(SNP = paste0("rs", 1:6), BETA = c(1, 2, 3, -1, -2, 1),
                   P = 1e-10)
  d2 <- data.frame(SNP = paste0("rs", 1:6), BETA = c(1, 2, 3, -1, -2, -1),
                   P = 1e-10)
  plt <- effect_compare_plot(d1, d2, show_ci = FALSE, label_top_n = 0)
  lim <- ggplot2::ggplot_build(plt)$plot$scales$get_scales("colour")$get_limits()
  expect_equal(lim, c("concordant", "discordant"))
})

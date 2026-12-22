test_that("circular_manhattan works as expected", {
  df <- data.frame(
    CHR = rep(1:5, each = 50),
    BP = rep(seq(1e6, 50e6, length.out = 50), 5),
    P = runif(250),
    SNP = paste0("rs", 1:250)
  )
  plt <- circular_manhattan(df)
  expect_s3_class(plt, "ggplot")
})

test_that("circular_manhattan handles multi-ring", {
  df1 <- data.frame(
    CHR = rep(1:3, each = 30),
    BP = rep(seq(1e6, 30e6, length.out = 30), 3),
    P = runif(90)
  )
  df2 <- df1
  df2$P <- runif(90)^2
  plt <- circular_manhattan(list(Trait1 = df1, Trait2 = df2))
  expect_s3_class(plt, "ggplot")
})

test_that("circular_manhattan with palette name works as expected", {
  plt <- circular_manhattan(example_gwas, colors = "nature")
  expect_s3_class(plt, "ggplot")
})

test_that("circular_manhattan highlight and label works as expected", {
  snps <- head(example_gwas$SNP[order(example_gwas$P)], 3)
  plt <- circular_manhattan(example_gwas, highlight_snps = snps,
    label_top_n = 2)
  expect_s3_class(plt, "ggplot")
})

test_that("circular_manhattan rings share chromosome angles", {
  a <- data.frame(CHR = c(1L, 1L, 2L, 3L), BP = c(1e6, 200e6, 10e6, 100e6),
                  P = c(0.5, 0.5, 1e-9, 0.5), SNP = c("a", "b", "rsX", "c"))
  b <- data.frame(CHR = c(1L, 1L, 2L, 3L), BP = c(1e6, 100e6, 10e6, 200e6),
                  P = c(0.5, 0.5, 1e-9, 0.5), SNP = c("a", "b", "rsX", "c"))
  d <- circular_manhattan(list(T1 = a, T2 = b))$data
  angle <- d$angle[d$SNP == "rsX"]
  expect_length(angle, 2)
  expect_equal(angle[1], angle[2])
})

test_that("circular_manhattan thinning keeps the top labelled SNPs", {
  set.seed(5)
  n <- 30000
  df <- data.frame(CHR = rep(1:3, each = n / 3), BP = rep(seq_len(n / 3) * 100, 3),
                   P = 10^-runif(n, 0, 20), SNP = paste0("rs", seq_len(n)))
  # neighbours with almost equal p fall into one grid cell
  df$P[c(10, 11, 20000)] <- c(3e-60, 3.01e-60, 1e-80)
  plt <- circular_manhattan(df, downsample_n = 1000, label_top_n = 3)
  expect_lt(nrow(plt$data), n)
  expect_true(all(c("rs10", "rs11", "rs20000") %in% plt$data$SNP))
})

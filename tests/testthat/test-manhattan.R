test_that("manhattan_plot returns ggplot", {
  df <- data.frame(
    CHR = rep(1:3, each = 100),
    BP = rep(seq(1000, 100000, length.out = 100), 3),
    P = runif(300),
    SNP = paste0("rs", 1:300)
  )
  plt <- manhattan_plot(df)
  expect_s3_class(plt, "ggplot")
})

test_that("manhattan_plot handles gwas_data input", {
  df <- data.frame(
    CHR = rep(1:2, each = 50),
    BP = rep(seq(1000, 50000, length.out = 50), 2),
    P = runif(100)
  )
  gd <- as_gwas_data(df)
  plt <- manhattan_plot(gd)
  expect_s3_class(plt, "ggplot")
})

test_that("manhattan_plot handles chromosome subsetting", {
  df <- data.frame(
    CHR = rep(1:5, each = 50),
    BP = rep(seq(1000, 50000, length.out = 50), 5),
    P = runif(250)
  )
  plt <- manhattan_plot(df, chromosomes = c(1, 3))
  expect_s3_class(plt, "ggplot")
})

test_that("manhattan_plot handles labeling", {
  df <- data.frame(
    CHR = rep(1:2, each = 50),
    BP = rep(seq(1000, 50000, length.out = 50), 2),
    P = c(runif(99), 1e-10),
    SNP = paste0("rs", 1:100)
  )
  plt <- manhattan_plot(df, label_top_n = 3)
  expect_s3_class(plt, "ggplot")
})

test_that("manhattan_plot handles highlighting", {
  df <- data.frame(
    CHR = rep(1:2, each = 50),
    BP = rep(seq(1000, 50000, length.out = 50), 2),
    P = runif(100),
    SNP = paste0("rs", 1:100)
  )
  plt <- manhattan_plot(df, highlight_snps = c("rs1", "rs50"))
  expect_s3_class(plt, "ggplot")
})

test_that("manhattan_plot y_truncate works as expected", {
  df <- example_gwas
  df$P[1] <- 1e-50
  plt <- manhattan_plot(df, y_truncate = 15)
  expect_s3_class(plt, "ggplot")
})

test_that("single y_truncate compresses high points instead of dropping them", {
  df <- data.frame(
    CHR = rep(1:2, each = 50),
    BP = rep(seq(1000, 50000, length.out = 50), 2),
    P = runif(100, 0.01, 1),
    SNP = paste0("rs", 1:100)
  )
  # peaks that fall inside the truncated range must all survive
  df$P[1:4] <- 10^(-c(20, 30, 40, 50))
  plt <- manhattan_plot(df, y_truncate = 15)
  expect_true(all(c(20, 30, 40, 50) %in% round(plt$data$LOG10P)))
})

test_that("manhattan_plot thinning keeps the background and the top labels", {
  set.seed(3)
  n <- 30000
  df <- data.frame(CHR = rep(1:3, each = n / 3), BP = rep(seq_len(n / 3) * 100, 3),
                   P = sample(c(10^-runif(20000, 3, 40), runif(10000, 1e-3, 1))),
                   SNP = paste0("rs", seq_len(n)))
  # rs10 and rs11 fall into one grid cell
  df$P[c(10, 11, 20000)] <- c(3e-60, 3.01e-60, 1e-80)
  plt <- suppressMessages(manhattan_plot(df, downsample_n = 1000, label_top_n = 3))
  expect_lt(nrow(plt$data), n)
  expect_gt(sum(plt$data$P >= 1e-3), 100)
  expect_true(all(c("rs10", "rs11", "rs20000") %in% plt$data$SNP))
})

test_that("manhattan_plot thins on the broken y-axis scale", {
  set.seed(4)
  df <- data.frame(CHR = 1, BP = seq_len(20000), P = 10^-runif(20000, 0, 10))
  df$P[1] <- 1e-200
  full <- suppressMessages(manhattan_plot(df, downsample_n = 100))
  cut <- suppressMessages(manhattan_plot(df, downsample_n = 100, y_truncate = 10))
  expect_gt(nrow(cut$data), nrow(full$data))
})

test_that(".truncate_y maps values onto the broken axis", {
  y <- c(5, 12, 30, 100)
  single <- .truncate_y(y, 10, max_val = 100)
  expect_equal(single[1], 5)
  expect_equal(single[4], 10 + 2.5 * 0.15 + 2.5 * 0.85)
  gap <- .truncate_y(y, c(10, 20), max_val = 100)
  expect_true(is.na(gap[2]))
  expect_equal(gap[3], 10 + 0.375 + 10 / 80 * 2.125)
})

test_that("the y_truncate break mark only covers the axis line", {
  df <- example_gwas
  df$P[1] <- 1e-50
  plt <- manhattan_plot(df, y_truncate = 15)
  ann <- Filter(function(l) inherits(l$geom, "GeomCustomAnn"), plt$layers)
  box <- ann[[1]]$geom_params$grob$children[[1]]
  expect_lte(grid::convertWidth(box$width, "mm", valueOnly = TRUE), 2)
})

test_that("manhattan_plot drops only variants without a drawable p-value", {
  df <- example_gwas[1:100, ]
  expect_equal(nrow(manhattan_plot(df)$data), 100)
  df$P[c(3, 7)] <- NA
  plt <- suppressMessages(suppressWarnings(manhattan_plot(df)))
  expect_equal(nrow(plt$data), 98)
})

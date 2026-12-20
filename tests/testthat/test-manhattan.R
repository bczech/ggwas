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

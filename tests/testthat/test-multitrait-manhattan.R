test_that("multitrait_manhattan works as expected", {
  df1 <- data.frame(
    CHR = rep(1:2, each = 50),
    BP = rep(seq(1e6, 50e6, length.out = 50), 2),
    P = runif(100),
    SNP = paste0("rs", 1:100)
  )
  df2 <- df1
  df2$P <- runif(100)^2
  plt <- multitrait_manhattan(Trait1 = df1, Trait2 = df2)
  expect_s3_class(plt, "ggplot")
})

test_that("multitrait_manhattan works with palette name", {
  df1 <- data.frame(CHR = rep(1:2, each = 30),
    BP = rep(seq(1e6, 30e6, length.out = 30), 2),
    P = runif(60), SNP = paste0("rs", 1:60))
  df2 <- df1
  df2$P <- runif(60)
  plt <- multitrait_manhattan(A = df1, B = df2, colors = "nature")
  expect_s3_class(plt, "ggplot")
})

test_that("multitrait_manhattan works with custom shapes", {
  df1 <- data.frame(CHR = rep(1, 30), BP = seq(1e6, 30e6, length.out = 30),
    P = runif(30), SNP = paste0("rs", 1:30))
  df2 <- df1
  df2$P <- runif(30)
  plt <- multitrait_manhattan(X = df1, Y = df2,
    shapes = c(X = 16L, Y = 17L))
  expect_s3_class(plt, "ggplot")
})

test_that("multitrait_manhattan highlight_shared works", {
  df1 <- data.frame(CHR = rep(1:2, each = 50),
    BP = rep(seq(1e6, 50e6, length.out = 50), 2),
    P = runif(100), SNP = paste0("rs", 1:100))
  df2 <- df1
  df2$P <- runif(100)^3
  plt <- multitrait_manhattan(A = df1, B = df2, highlight_shared = TRUE)
  expect_s3_class(plt, "ggplot")
})

test_that("multitrait_manhattan with three traits works as expected", {
  df1 <- data.frame(CHR = rep(1:2, each = 30),
    BP = rep(seq(1e6, 30e6, length.out = 30), 2),
    P = runif(60), SNP = paste0("rs", 1:60))
  df2 <- df1
  df2$P <- runif(60)^2
  df3 <- df1
  df3$P <- runif(60)^3
  plt <- multitrait_manhattan(A = df1, B = df2, C = df3)
  expect_s3_class(plt, "ggplot")
})

test_that("multitrait_manhattan accepts traits with different columns", {
  df1 <- data.frame(CHR = rep(1:2, each = 30),
    BP = rep(seq(1e6, 30e6, length.out = 30), 2),
    P = runif(60), SNP = paste0("rs", 1:60))
  df2 <- df1
  df2$BETA <- rnorm(60)
  df2$AF <- runif(60)
  plt <- multitrait_manhattan(A = df1, B = df2, highlight_shared = TRUE)
  expect_s3_class(plt, "ggplot")
  expect_setequal(levels(plt$data$trait), c("A", "B"))
  expect_equal(nrow(plt$data), 120)
})

test_that("multitrait_manhattan draws legend keys larger than the points", {
  df1 <- data.frame(CHR = rep(1:2, each = 30),
    BP = rep(seq(1e6, 30e6, length.out = 30), 2),
    P = runif(60), SNP = paste0("rs", 1:60))
  plt <- multitrait_manhattan(A = df1, B = df1, point_size = 0.3)
  keys <- ggplot2::get_guide_data(plt, "colour")
  expect_equal(nrow(keys), 2)
  key_aes <- plt$scales$get_scales("colour")$guide$params$override.aes
  expect_equal(key_aes$size, 3)
})

test_that("smart_downsample drops points that share a grid cell", {
  set.seed(1)
  df <- data.frame(CHR = 1, BP = sample(1e4, 1e5, replace = TRUE),
                   P = runif(1e5), SNP = paste0("rs", seq_len(1e5)))
  result <- smart_downsample(df, grid = c(100, 50))
  expect_lte(nrow(result), 101 * 51)
  expect_gt(nrow(result), 100)
})

test_that("smart_downsample keeps the most significant point of a cell", {
  df <- data.frame(CHR = 1, BP = c(1, 2, 1e6), P = c(1e-5, 2e-5, 1e-300),
                   SNP = c("a", "b", "c"))
  result <- smart_downsample(df, grid = c(10, 10))
  expect_equal(result$SNP, c("a", "c"))
})

test_that("smart_downsample keeps the background when most variants are significant", {
  set.seed(1)
  n <- 20000
  df <- data.frame(CHR = rep(1:4, each = n / 4), BP = rep(seq_len(n / 4) * 1000, 4),
                   P = sample(c(10^-runif(15000, 3, 50), runif(5000, 1e-3, 1))))
  result <- smart_downsample(df, grid = c(200, 100))
  bg <- result[result$P >= 1e-3, ]
  expect_gt(nrow(bg), 100)
  expect_setequal(unique(bg$CHR), 1:4)
})

test_that("smart_downsample never drops a point alone in its cell", {
  df <- data.frame(CHR = 1, BP = c(seq_len(1000), 5e6, 9e6),
                   P = c(rep(0.5, 1000), 0.2, 0.9))
  result <- smart_downsample(df, grid = c(100, 100))
  expect_true(all(c(5e6, 9e6) %in% result$BP))
})

test_that("smart_downsample keeps rows given in keep", {
  df <- data.frame(CHR = 1, BP = rep(1, 1000), P = runif(1000),
                   SNP = paste0("rs", 1:1000))
  by_index <- smart_downsample(df, keep = c(5, 999))
  by_flag <- smart_downsample(df, keep = df$SNP %in% c("rs5", "rs999"))
  expect_true(all(c("rs5", "rs999") %in% by_index$SNP))
  expect_identical(by_index, by_flag)
})

test_that("smart_downsample keeps rows in their original order", {
  set.seed(2)
  df <- data.frame(CHR = rep(1:3, each = 500), BP = rep(seq_len(500), 3),
                   P = runif(1500))
  result <- smart_downsample(df, grid = c(20, 20))
  expect_false(is.unsorted(as.integer(rownames(result))))
})

test_that("smart_downsample thins on the y values it is given", {
  df <- data.frame(CHR = 1, BP = seq_len(1000), P = 0.5,
                   y = rep(seq(0, 10, length.out = 100), 10))
  flat <- smart_downsample(df, y = rep(1, 1000), grid = c(10, 10))
  spread <- smart_downsample(df, y = df$y, grid = c(10, 10))
  expect_lt(nrow(flat), nrow(spread))
})

test_that(".grid_thin keeps points with non-finite coordinates", {
  idx <- .grid_thin(c(1, 1, NA, 2), c(1, 1, 1, Inf), grid = c(10, 10))
  expect_equal(idx, c(1, 3, 4))
})

test_that(".grid_thin sizes the grid on y_lim and keeps cells apart above it", {
  y <- c(0.1, 0.4, 50, 50.4)
  expect_equal(.grid_thin(rep(1, 4), y, grid = c(1, 10)), 2:4)
  expect_equal(.grid_thin(rep(1, 4), y, grid = c(1, 10), y_lim = c(0, 1)), 1:4)
  # row 2 of x-column 0 must not share a key with row 0 of x-column 1
  expect_equal(.grid_thin(c(2, 1), c(0.5, 2.5), grid = c(1, 1), y_lim = c(0, 1)), 1:2)
})

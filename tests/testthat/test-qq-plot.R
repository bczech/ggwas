test_that("qq_plot works as expected", {
  plt <- qq_plot(runif(500))
  expect_s3_class(plt, "ggplot")
})

test_that("qq_plot works with gwas_data input", {
  df <- data.frame(CHR = rep(1, 200), BP = 1:200, P = runif(200))
  gd <- as_gwas_data(df)
  plt <- qq_plot(gd)
  expect_s3_class(plt, "ggplot")
})

test_that("qq_plot handles stratified groups", {
  df <- data.frame(
    CHR = rep(1, 200), BP = 1:200, P = runif(200),
    group = rep(c("A", "B"), 100)
  )
  gd <- as_gwas_data(df)
  plt <- qq_plot(gd, group = "group")
  expect_s3_class(plt, "ggplot")
})

test_that("qq_plot without CI works as expected", {
  plt <- qq_plot(example_gwas, ci = NULL, show_lambda = TRUE)
  expect_s3_class(plt, "ggplot")
})

test_that("qq_plot custom colors works as expected", {
  plt <- qq_plot(example_gwas, point_color = "red", line_color = "blue")
  expect_s3_class(plt, "ggplot")
})

test_that("qq_plot downsampling works as expected", {
  plt <- qq_plot(example_gwas, downsample = TRUE, downsample_n = 100)
  expect_s3_class(plt, "ggplot")
})

test_that("grouped qq_plot uses the p column", {
  set.seed(1)
  df <- data.frame(pval = c(runif(100), runif(100)^3),
                   trait = rep(c("A", "B"), each = 100))
  plt <- qq_plot(df, p = "pval", group = "trait")
  expect_equal(max(plt$data$observed[plt$data$group == "B"]),
               max(-log10(df$pval[df$trait == "B"])))
  df$P <- runif(200)
  plt <- qq_plot(df, p = "pval", group = "trait")
  expect_equal(max(plt$data$observed[plt$data$group == "B"]),
               max(-log10(df$pval[df$trait == "B"])))
})

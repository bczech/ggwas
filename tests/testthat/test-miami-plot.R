test_that("miami_plot returns patchwork", {
  df <- data.frame(
    CHR = rep(1:2, each = 50),
    BP = rep(seq(1000, 50000, length.out = 50), 2),
    P = runif(100)
  )
  plt <- miami_plot(df, df)
  expect_true(inherits(plt, "patchwork") || inherits(plt, "ggplot"))
})

test_that("miami_plot accepts titles", {
  plt <- miami_plot(example_gwas, example_gwas,
    top_title = "A", bottom_title = "B")
  expect_true(inherits(plt, "patchwork") || inherits(plt, "ggplot"))
})

test_that("miami_plot accepts custom colors", {
  plt <- miami_plot(example_gwas, example_gwas,
    colors = c("red", "blue"))
  expect_true(inherits(plt, "patchwork") || inherits(plt, "ggplot"))
})

test_that("miami_plot puts a variant at the same x in both panels", {
  top <- data.frame(CHR = c(1L, 1L, 2L, 3L), BP = c(1e6, 200e6, 10e6, 100e6),
                    P = c(0.5, 0.5, 1e-9, 0.5), SNP = c("a", "b", "rsX", "c"))
  bot <- data.frame(CHR = c(1L, 1L, 2L, 3L), BP = c(1e6, 100e6, 10e6, 200e6),
                    P = c(0.5, 0.5, 1e-9, 0.5), SNP = c("a", "b", "rsX", "c"))
  m <- miami_plot(top, bot, bottom_highlight = "rsX", bottom_label = "rsX")
  x_of <- function(p) p$data$BP_CUM[p$data$SNP == "rsX"]
  x_range <- function(p) ggplot2::ggplot_build(p)$layout$panel_params[[1]]$x.range
  expect_equal(x_of(m[[1]]), x_of(m[[2]]))
  expect_equal(x_range(m[[1]]), x_range(m[[2]]))
  geoms <- vapply(m[[2]]$layers, function(l) class(l$geom)[1], "")
  expect_true("GeomTextRepel" %in% geoms)
  expect_equal(sum(geoms == "GeomPoint"), 2)
})

test_that("miami_plot top panel keeps its x labels hidden under a theme added with &", {
  g <- data.frame(CHR = rep(1:2, each = 50), BP = rep(seq(1e6, 50e6, by = 1e6), 2),
                  P = runif(100), SNP = paste0("rs", 1:100))
  plt <- miami_plot(g, g) & theme_nature()
  gt <- ggplot2::ggplotGrob(plt[[1]])
  axis <- gt$grobs[[which(gt$layout$name == "axis-b")]]$children$axis
  expect_false(any(vapply(axis$grobs, inherits, logical(1), what = "titleGrob")))
})

#' Thin overlapping points before plotting
#'
#' Splits the panel into a fine grid in plot coordinates (genome position by
#' plotted value) and keeps one point per grid cell, the one with the largest
#' value, plus every row in `keep`. A cell is much smaller than a plotted
#' point, so each removed point lies under one that is drawn. A point alone in
#' its cell is never removed, so no p-value cut-off is involved and the
#' background of a Manhattan plot is drawn at its true density.
#'
#' @param data A data.frame with CHR and BP columns.
#' @param y Plotted value of each row, -log10(p) by default.
#' @param keep Row indices or a logical vector of rows to always keep.
#' @param grid Number of cells along the x and y axes.
#' @param y_lim Visible y range, when the axis does not span all values
#'   (e.g. `y_limit`); the grid covers this range.
#' @return The kept rows of `data`, in their original order.
#' @noRd
smart_downsample <- function(data,
                             y = .neglog10p(data),
                             keep = NULL,
                             grid = c(2000, 1000),
                             y_lim = NULL) {
  chr_len <- tapply(as.numeric(data$BP), data$CHR, max, na.rm = TRUE)
  offset <- c(0, cumsum(chr_len))[seq_along(chr_len)]
  names(offset) <- names(chr_len)
  x <- data$BP + offset[as.character(data$CHR)]

  idx <- .grid_thin(x, y, group = data$CHR, grid = grid, y_lim = y_lim)
  if (!is.null(keep)) {
    if (is.logical(keep)) keep <- which(keep)
    idx <- sort(unique(c(idx, keep)))
  }
  data[idx, , drop = FALSE]
}

#' Indices of one point per grid cell (largest y wins)
#'
#' Rows with a non-finite x or y are always kept. `group` keeps points of
#' different groups (e.g. chromosomes) out of a shared cell. `y_lim` sets the
#' y range the grid covers; values outside it are binned with the same step.
#' @noRd
.grid_thin <- function(x, y, group = NULL, grid = c(2000, 1000), y_lim = NULL) {
  ok <- which(is.finite(x) & is.finite(y))
  if (length(ok) == 0) return(seq_along(x))
  xs <- x[ok]
  ys <- y[ok]
  x_step <- diff(range(xs)) / grid[1]
  if (is.null(y_lim)) y_lim <- range(ys)
  y_step <- diff(y_lim) / grid[2]
  if (x_step == 0) x_step <- 1
  if (y_step == 0) y_step <- 1
  xb <- floor((xs - min(xs)) / x_step)
  yb <- floor((ys - y_lim[1]) / y_step)
  # values outside y_lim fall outside 0..grid[2], so size the key on the data
  yb <- yb - min(yb)
  gb <- if (is.null(group)) 0 else match(group[ok], unique(group[ok]))
  key <- (gb * (max(xb) + 1) + xb) * (max(yb) + 1) + yb
  o <- order(ys, decreasing = TRUE)
  first <- o[!duplicated(key[o])]
  sort(c(ok[first], setdiff(seq_along(x), ok)))
}

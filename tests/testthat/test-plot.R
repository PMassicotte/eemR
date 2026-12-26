get_display_calls <- function(rec, fn_name) {
  Filter(
    function(item) identical(item[[2]][[1]]$name, fn_name),
    rec[[1]]
  )
}

test_that("plot.eemlist forwards filled.contour and title arguments", {
  folder <- system.file("extdata/cary/scans_day_1/", package = "eemR")
  eems <- eem_read(folder, import_function = "cary")

  pdf(NULL)
  on.exit(
    if (dev.cur() > 1) {
      dev.off()
    },
    add = TRUE
  )
  dev.control("enable")

  plot(eems, which = 3)
  p_default <- recordPlot()
  default_titles <- get_display_calls(p_default, "C_title")
  default_rect <- get_display_calls(p_default, "C_rect")[[1]][[2]]
  default_n_rects <- length(default_rect[[3]])

  expect_equal(length(default_titles), 3)
  expect_equal(default_titles[[1]][[2]][[2]], "Fluorescence\nintensity")
  expect_equal(default_titles[[3]][[2]][[2]], "sample2\n")
  expect_equal(default_titles[[3]][[2]][[4]], "Excitation (nm.)")
  expect_equal(default_titles[[3]][[2]][[5]], "Emission (nm.)")

  custom_title <- "Custom sample title"
  plot(eems, which = 3, main = custom_title, xlab = "Ex", ylab = "Em")
  p_title <- recordPlot()
  custom_titles <- get_display_calls(p_title, "C_title")
  expect_equal(length(custom_titles), 3)
  expect_equal(custom_titles[[1]][[2]][[2]], "Fluorescence\nintensity")
  expect_equal(custom_titles[[3]][[2]][[2]], custom_title)
  expect_equal(custom_titles[[3]][[2]][[4]], "Ex")
  expect_equal(custom_titles[[3]][[2]][[5]], "Em")

  plot(eems, which = 3, nlevels = 15)
  p_nlevels <- recordPlot()
  nlevels_rect <- get_display_calls(p_nlevels, "C_rect")[[1]][[2]]
  expect_true(length(nlevels_rect[[3]]) > default_n_rects)

  custom_levels <- c(0, 10, 20, 40)
  custom_cols <- c("#FF0000", "#00FF00", "#0000FF")
  plot(
    eems,
    which = 3,
    levels = custom_levels,
    col = custom_cols,
    key.title = title("Intensity")
  )
  p_levels <- recordPlot()
  levels_rect <- get_display_calls(p_levels, "C_rect")[[1]][[2]]
  levels_titles <- get_display_calls(p_levels, "C_title")
  expect_equal(c(levels_rect[[3]][1], levels_rect[[5]]), custom_levels)
  expect_equal(levels_rect$col, custom_cols)
  expect_equal(levels_titles[[1]][[2]][[2]], "Intensity")

  plot(eems, which = 3, color.palette = grDevices::terrain.colors)
  p_pal <- recordPlot()
  pal_rect <- get_display_calls(p_pal, "C_rect")[[1]][[2]]
  expect_equal(
    pal_rect$col,
    grDevices::terrain.colors(length(pal_rect[[3]]))
  )
  expect_false(identical(pal_rect$col, default_rect$col))
})

test_that("plot.eemlist handles partial matches and unknown args cleanly", {
  folder <- system.file("extdata/cary/scans_day_1/", package = "eemR")
  eems <- eem_read(folder, import_function = "cary")

  pdf(NULL)
  on.exit(
    if (dev.cur() > 1) {
      dev.off()
    },
    add = TRUE
  )
  dev.control("enable")

  plot(eems, which = 3, plot.t = title("PartialPT"), key.t = title("PKT"))
  p_partial <- recordPlot()
  partial_titles <- get_display_calls(p_partial, "C_title")
  expect_equal(length(partial_titles), 3)
  expect_equal(partial_titles[[1]][[2]][[2]], "PKT")
  expect_equal(partial_titles[[3]][[2]][[2]], "PartialPT")

  expect_error(
    plot(eems, which = 3, plot.t = title("A"), plot.title = title("B")),
    "matched by multiple actual arguments"
  )

  plot(eems, which = 3, nlevels = 15)
  p_nlevels <- recordPlot()
  nlevels_count <- length(get_display_calls(p_nlevels, "C_rect")[[1]][[2]][[3]])

  plot(eems, which = 3, nlevel = 15)
  p_nlevel <- recordPlot()
  nlevel_count <- length(get_display_calls(p_nlevel, "C_rect")[[1]][[2]][[3]])
  expect_equal(nlevel_count, nlevels_count)

  expect_warning(
    plot(eems, which = 3, breaks = c(0, 10, 20)),
    '"breaks" is not a graphical parameter'
  )
})

test_that(".plot_eem evaluates local variables in direct caller frame", {
  folder <- system.file("extdata/cary/scans_day_1/", package = "eemR")
  eems <- eem_read(folder, import_function = "cary")

  pdf(NULL)
  on.exit(
    if (dev.cur() > 1) {
      dev.off()
    },
    add = TRUE
  )
  dev.control("enable")

  direct_call <- function(eem_obj) {
    local_main <- "Direct caller main"
    local_levels <- c(0, 15, 30)
    .plot_eem(eem_obj, FALSE, main = local_main, levels = local_levels)
  }

  direct_call(eems[[3]])
  p_direct <- recordPlot()
  direct_titles <- get_display_calls(p_direct, "C_title")
  direct_rect <- get_display_calls(p_direct, "C_rect")[[1]][[2]]
  expect_equal(direct_titles[[3]][[2]][[2]], "Direct caller main")
  expect_equal(c(direct_rect[[3]][1], direct_rect[[5]]), c(0, 15, 30))
})

test_that("code compiled with opencvConfig() flags loads without LD_LIBRARY_PATH", {
  skip_on_cran()
  skip_if_not(isOpenCVInstalled(), "OpenCV is not installed")

  r_bin <- file.path(R.home("bin"), "R")
  cxx <- suppressWarnings(
    system2(r_bin, c("CMD", "config", "CXX"), stdout = TRUE, stderr = FALSE)
  )
  skip_if(
    length(cxx) == 0 || !nzchar(Sys.which(strsplit(cxx, " ")[[1]][1])),
    "No C++ compiler is available"
  )

  dir <- withr::local_tempdir()
  file.copy(test_path("fixtures", "opencv_probe.cpp"), dir)
  withr::local_dir(dir)
  withr::local_envvar(
    PKG_CPPFLAGS = paste(
      capture.output(opencvConfig("cflags")),
      collapse = " "
    ),
    PKG_LIBS = paste(capture.output(opencvConfig("libs")), collapse = " ")
  )

  build <- suppressWarnings(
    system2(
      r_bin,
      c("CMD", "SHLIB", "opencv_probe.cpp"),
      stdout = TRUE,
      stderr = TRUE
    )
  )
  expect_null(attr(build, "status"), info = paste(build, collapse = "\n"))

  so <- normalizePath(
    file.path(dir, paste0("opencv_probe", .Platform$dynlib.ext)),
    winslash = "/",
    mustWork = FALSE
  )
  code <- sprintf(
    "dyn.load('%s'); cat(.Call('opencv_probe_version'))",
    so
  )
  withr::local_envvar(LD_LIBRARY_PATH = NA)
  result <- suppressWarnings(
    system2(
      file.path(R.home("bin"), "Rscript"),
      c("-e", shQuote(code)),
      stdout = TRUE,
      stderr = TRUE
    )
  )
  expect_null(attr(result, "status"), info = paste(result, collapse = "\n"))
  expect_match(opencvVersion(), tail(result, 1), fixed = TRUE)
})

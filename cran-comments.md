## Test environments

* Local macOS (arm64), `devtools::check(remote = TRUE, cran = TRUE)`: R 4.6.2
  and R 4.7.0 (R Under development, 2026-06-24 r90190).
* GitHub Actions (R-CMD-check): macOS (R release), Windows (R release),
  Ubuntu (R devel, release, oldrel-1).
* R-hub (R-devel): Linux, macOS, Windows.
* win-builder: R release (4.6.2 ucrt) and R devel (2026-11-17 r90926 ucrt).
  Each run gave 1 NOTE.

## R CMD check results

0 errors | 0 warnings | 1 note

* `checking CRAN incoming feasibility`: "Days since last update: 3".

This release fixes a regression in 5.10.0. On Linux, `opencvConfig()` returned
linker flags without an rpath, so packages that link against OpenCV failed to
load.

## Downstream dependencies

There are currently no downstream dependencies for this package.

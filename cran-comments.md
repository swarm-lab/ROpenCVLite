## Test environments

* Local macOS (arm64, R 4.6.2): `devtools::check(document = FALSE)`.
* GitHub Actions (R-CMD-check): macOS (R release), Windows (R release),
  Ubuntu (R devel, release, oldrel-1).
* win-builder (R-devel, 2026-11-17 r90926 ucrt): Status OK.

## R CMD check results

0 errors | 0 warnings | 0 notes

This is a major version increase (4.130.0 -> 5.10.0). It targets OpenCV 5.1.0.
The previous version targeted OpenCV 4.13.0.

## Downstream dependencies

There are currently no downstream dependencies for this package.

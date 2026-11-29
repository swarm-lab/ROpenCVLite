#' @title Install Location of OpenCV
#'
#' @description This function returns the location at which OpenCV is installed.
#'
#' @return A character string.
#'
#' @author Simon Garnier, \email{garnier@@njit.edu}
#'
#' @examples
#' \dontrun{
#'  OpenCVPath()
#' }
#'
#' @export
OpenCVPath <- function() {
  pkgPath <- find.package("ROpenCVLite")

  if (file.exists(paste0(pkgPath, "/path"))) {
    path <- readLines(paste0(pkgPath, "/path"), 1)
  } else {
    path <- character()
  }

  if (length(path) == 0) {
    path <- defaultOpenCVPath()
  }

  if (dir.exists(paste0(path, "/include/"))) {
    path
  } else {
    stop(
      "OpenCV is not installed on this system. Please use installOpenCV() to install it."
    )
  }
}


#' @title Check OpenCV Installation
#'
#' @description This function checks that OpenCV is installed and accessible.
#'
#' @return A boolean.
#'
#' @author Simon Garnier, \email{garnier@@njit.edu}
#'
#' @examples
#' isOpenCVInstalled()
#'
#' @export
isOpenCVInstalled <- function() {
  path <- try(OpenCVPath(), silent = TRUE)

  if (inherits(path, "try-error")) {
    FALSE
  } else if (!dir.exists(paste0(path, "/include/"))) {
    FALSE
  } else if (.Platform$OS.type == "windows") {
    file.exists(paste0(path, "/OpenCVConfig-version.cmake"))
  } else {
    odir <- dir(path)
    lib <- odir[grepl("lib", odir)]
    cmakeDir <- paste0(path, "/", lib, "/cmake")
    dir.exists(cmakeDir) && any(grepl("^opencv[0-9]+$", dir(cmakeDir)))
  }
}


#' @title Check Cmake Installation
#'
#' @description This function checks that Cmake is installed on the system.
#'
#' @return A boolean.
#'
#' @author Simon Garnier, \email{garnier@@njit.edu}
#'
#' @examples
#' isCmakeInstalled()
#'
#' @export
isCmakeInstalled <- function() {
  if (.Platform$OS.type == "windows") {
    rtools <- tryCatch(.findRtools(), error = function(e) NULL)
    cmake_path <- if (!is.null(rtools) && rtools$version >= "4.2") {
      paste0(rtools$path, "/x86_64-w64-mingw32.static.posix/bin/cmake.exe")
    } else {
      system("where cmake.exe", intern = TRUE)[1]
    }
    cmake <- !is.na(cmake_path) &&
      nchar(cmake_path) > 0 &&
      file.exists(cmake_path)
  } else {
    cmake <- system("cmake --version", ignore.stdout = TRUE) == 0
  }

  if (cmake) {
    cmake
  } else {
    message(
      "------------------ CMAKE NOT FOUND --------------------\n",
      "\n",
      "CMake was not found on the PATH. Please install CMake:\n",
      "\n",
      " - installr::install.cmake()  (Windows; inside the R console)\n",
      " - yum install cmake          (Fedora/CentOS; inside a terminal)\n",
      " - apt install cmake          (Debian/Ubuntu; inside a terminal)\n",
      " - brew install cmake         (MacOS; inside a terminal with Homebrew)\n",
      " - port install cmake         (MacOS; inside a terminal with MacPorts)\n",
      "\n",
      "Alternatively install CMake from: <https://cmake.org/>\n",
      "\n",
      "-------------------------------------------------------\n"
    )
    cmake
  }
}


.parse_opencv_version <- function(path) {
  pc <- utils::read.table(path, sep = "\t")[1, 1]
  paste0("Version ", gsub(")", "", gsub(".*VERSION ", "", pc)))
}


#' @title OpenCV Version
#'
#' @description This function determines the version of OpenCV installed within
#'  R.
#'
#' @return A character string.
#'
#' @author Simon Garnier, \email{garnier@@njit.edu}
#'
#' @examples
#' if (isOpenCVInstalled()) {
#'   opencvVersion()
#' }
#'
#' @export
opencvVersion <- function() {
  if (isOpenCVInstalled()) {
    if (.Platform$OS.type == "windows") {
      .parse_opencv_version(paste0(OpenCVPath(), "/OpenCVConfig-version.cmake"))
    } else {
      odir <- dir(OpenCVPath())
      lib <- odir[grepl("lib", odir)]
      cmakeDir <- paste0(OpenCVPath(), "/", lib, "/cmake")
      opencvDir <- dir(cmakeDir)
      opencvDir <- opencvDir[grepl("^opencv[0-9]+$", opencvDir)][1]
      pcPath <- paste0(
        "/",
        lib,
        "/cmake/",
        opencvDir,
        "/OpenCVConfig-version.cmake"
      )
      .parse_opencv_version(paste0(OpenCVPath(), pcPath))
    }
  } else {
    stop(
      "OpenCV is not installed on this system. Please use installOpenCV() to install it."
    )
  }
}


.opencvN <- function() {
  major <- strsplit(.opencv_version, ".", fixed = TRUE)[[1]][1]
  paste0("opencv", major)
}


#' @title C/C++ configuration options
#'
#' @description This function returns the configuration options for compiling
#'  C/C++-based packages against OpenCV installed by \code{\link{ROpenCVLite}}.
#'
#' @param output Either 'libs' for library configuration options or 'cflags' for
#'  C/C++ configuration flags.
#'
#' @param arch architecture relevant for Windows.  If \code{NULL}, then
#'  \code{R.version$arch} will be used.
#'
#' @return A concatenated character string (with \code{\link{cat}}) of the
#'  configuration options.
#'
#' @author Simon Garnier, \email{garnier@@njit.edu}
#'
#' @examples
#' \dontrun{
#'  if (isOpenCVInstalled()) {
#'    opencvConfig()
#'    opencvConfig(output = "cflags")
#'    opencvConfig(arch = R.version$arch)
#'  }
#' }
#'
#' @export
opencvConfig <- function(output = "libs", arch = NULL) {
  if (!isOpenCVInstalled()) {
    stop(
      "OpenCV is not installed on this system. Please use installOpenCV() to install it."
    )
  }

  prefix <- OpenCVPath()

  if (output == "libs") {
    if (.Platform$OS.type == "windows") {
      if (is.null(arch)) {
        arch <- R.version$arch
      }
      if (grepl("i386", arch)) {
        execPrefix <- paste0(prefix, "/x86/mingw")
      } else {
        execPrefix <- paste0(prefix, "/x64/mingw")
      }
      libDir <- paste0(execPrefix, "/lib")
      libs <- gsub("libopencv", "opencv", list.files(libDir, "lib*"))
      libs <- gsub("\\.a", "", libs)
      libs <- gsub("\\.dll", "", libs)
      libs <- ifelse(substring(libs, 1, 3) == "lib", substring(libs, 4), libs)
      libs <- paste0("-l", libs)
      cat(paste0('-L"', utils::shortPathName(libDir), '"'), libs)
    } else {
      execPrefix <- prefix
      odir <- dir(execPrefix)
      lib <- odir[grepl("lib", odir)]
      libDir <- paste0(execPrefix, "/", lib)
      pkgconfig_dirs <- libDir[dir.exists(paste0(libDir, "/pkgconfig"))]

      pkg_config <- Sys.which("pkg-config")
      used_pkgconfig <- FALSE

      if (nchar(pkg_config) > 0 && length(pkgconfig_dirs) > 0) {
        old_path <- Sys.getenv("PKG_CONFIG_PATH")
        Sys.setenv(
          PKG_CONFIG_PATH = paste(
            c(paste0(pkgconfig_dirs, "/pkgconfig"), old_path),
            collapse = ":"
          )
        )
        result <- system2(
          pkg_config,
          c("--libs", .opencvN()),
          stdout = TRUE,
          stderr = FALSE
        )
        Sys.setenv(PKG_CONFIG_PATH = old_path)
        status <- attr(result, "status")
        if (is.null(status) || status == 0) {
          cat(result)
          used_pkgconfig <- TRUE
        }
      }

      if (!used_pkgconfig) {
        libs <- gsub("libopencv", "opencv", list.files(libDir, "lib*"))
        libs <- gsub("\\.so", "", libs)
        libs <- gsub("\\.dylib", "", libs)
        libs <- libs[!grepl("\\.", libs)]
        libs <- paste0("-l", libs)
        if (Sys.info()[1] == "Darwin") {
          cat(paste0("-L", libDir, " ", paste0(libs, collapse = " ")))
        } else {
          cat(paste0(
            "-Wl,-rpath=",
            libDir,
            " ",
            "-L",
            libDir,
            " ",
            paste0(libs, collapse = " ")
          ))
        }
      }
    }
  } else if (output == "cflags") {
    if (.Platform$OS.type == "windows") {
      includedirOld <- paste0(prefix, "/include/opencv2")
      includedirNew <- paste0(prefix, "/include")

      if (is.null(arch)) {
        arch <- R.version$arch
      }
      if (grepl("i386", arch)) {
        execdir <- paste0(prefix, "/x86/mingw/bin")
      } else {
        execdir <- paste0(prefix, "/x64/mingw/bin")
      }

      cat(paste0(
        '-I"',
        utils::shortPathName(includedirOld),
        '" -I"',
        utils::shortPathName(includedirNew),
        '" -I"',
        utils::shortPathName(execdir),
        '"'
      ))
    } else {
      pkg_config <- Sys.which("pkg-config")
      pkgconfig_found <- FALSE

      if (nchar(pkg_config) > 0) {
        execPrefix <- prefix
        odir <- dir(execPrefix)
        lib <- odir[grepl("lib", odir)]
        libDir <- paste0(execPrefix, "/", lib)
        pkgconfig_dirs <- libDir[dir.exists(paste0(libDir, "/pkgconfig"))]

        if (length(pkgconfig_dirs) > 0) {
          old_path <- Sys.getenv("PKG_CONFIG_PATH")
          Sys.setenv(
            PKG_CONFIG_PATH = paste(
              c(paste0(pkgconfig_dirs, "/pkgconfig"), old_path),
              collapse = ":"
            )
          )
          result <- system2(
            pkg_config,
            c("--cflags", .opencvN()),
            stdout = TRUE,
            stderr = FALSE
          )
          Sys.setenv(PKG_CONFIG_PATH = old_path)
          status <- attr(result, "status")
          if (is.null(status) || status == 0) {
            cat(result)
            pkgconfig_found <- TRUE
          }
        }
      }

      if (!pkgconfig_found) {
        includedirOld <- paste0(prefix, "/include/", .opencvN())
        includedirNew <- paste0(prefix, "/include")
        cat(paste0("-I", includedirOld, " -I", includedirNew))
      }
    }
  } else {
    stop("output should be either 'libs' or 'cflags'")
  }
}


.findRtools <- function() {
  if (.Platform$OS.type != "windows") {
    stop("Rtools is Windows only.")
  }

  if (version$major < 4) {
    stop("ROpenCVLite requires a R version > 4.0.")
  }

  # Detect whichever Rtools 4.x is actually on PATH rather than guessing
  # from the R version (Rtools versioning does not always mirror R versioning)
  path <- strsplit(Sys.getenv("PATH"), ";")[[1]]
  ix <- grep("rtools4", path, ignore.case = TRUE)[1]
  if (is.na(ix)) {
    stop(
      "Rtools not found on PATH. Please install Rtools from https://cran.r-project.org/bin/windows/Rtools/"
    )
  }
  rtools <- sub("(?i).*(rtools4[0-9]*).*", "\\1", path[ix], perl = TRUE)
  rtools_path <- utils::shortPathName(sub(
    paste0("(?i)(", rtools, ").*"),
    "\\1",
    path[ix],
    perl = TRUE
  ))
  rtools_version <- system(
    paste0(
      "powershell -NoProfile (Get-Item ",
      rtools_path,
      "/unins000.exe).VersionInfo.ProductVersion"
    ),
    intern = TRUE
  )
  rtools_version <- gsub(" ", "", rtools_version)

  if (is.na(rtools_version)) {
    stop("Rtools unavailable or unsupported Rtools version.")
  }

  list(path = unname(rtools_path), version = unname(rtools_version))
}

#include <opencv2/core.hpp>

#define R_NO_REMAP
#include <R.h>
#include <Rinternals.h>

extern "C" SEXP opencv_probe_version() {
  std::string version = cv::getVersionString();
  return Rf_mkString(version.c_str());
}

class Multinest < Formula
  desc "Bayesian tool that calculates evidence and explores complex parameter spaces"
  homepage "https://github.com/JohannesBuchner/MultiNest"
  url "https://github.com/JohannesBuchner/MultiNest/archive/refs/tags/v3.10b.tar.gz"
  version "3.10b"
  sha256 "3ee341a063ef89bcbbdb9f4244f1469bc718814af30beaa1582617f7a36deada"
  head "https://github.com/JohannesBuchner/MultiNest.git", branch: "master"

  depends_on "cmake" => :build
  depends_on arch: :arm64
  depends_on "gcc" # for gfortran
  depends_on :macos
  depends_on "open-mpi"

  # Fix compile errors with gcc/gfortran >= 10
  # https://gcc.gnu.org/gcc-10/porting_to.html
  # https://github.com/JohannesBuchner/MultiNest/pull/2
  patch :DATA

  def install
    # Prevent race conditions during Fortran build
    ENV.deparallelize

    # Open MPI's Fortran wrapper adds -Wl,-flat_namespace to its compiler
    # flags. Override them to link with the default two-level namespace.
    ENV["OMPI_FCFLAGS"] = "-I#{formula_opt_include("open-mpi")} -I#{formula_opt_lib("open-mpi")}"

    system "cmake", "-S", ".", "-B", "build",
           "-DCMAKE_OSX_ARCHITECTURES=arm64",
           "-DCMAKE_Fortran_COMPILER=#{formula_opt_bin("open-mpi")}/mpif90",
           "-DCMAKE_C_COMPILER=#{formula_opt_bin("open-mpi")}/mpicc",
           "-DCMAKE_CXX_COMPILER=#{formula_opt_bin("open-mpi")}/mpicxx",
           "-DCMAKE_INSTALL_PREFIX=#{prefix}",
           "-DCMAKE_POLICY_VERSION_MINIMUM=3.5",
           *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Upstream installs an empty output directory for its examples.
    rm_r bin/"chains"

    doc.install("README")
    doc.install("LICENCE")
  end

  def caveats
    <<~EOS
      The example programs in #{opt_bin} write their output to a
      "chains" directory, which must exist in the current directory.

      Users are required to accept the license agreement given in the
      LICENCE file, found in #{doc}.
    EOS
  end

  test do
    mkdir "chains"
    assert_match "Sampling finished", shell_output(bin/"himmelblau")
  end
end

__END__
diff --git a/src/CMakeLists.txt b/src/CMakeLists.txt
index 91d892c..f07edca 100644
--- a/src/CMakeLists.txt
+++ b/src/CMakeLists.txt
@@ -35,6 +35,10 @@ foreach(lang C CXX Fortran)
     if(CMAKE_${lang}_COMPILER_ID STREQUAL GNU)
         MESSAGE(STATUS "Detected gfortran, adding -ffree-line-length-none compiler flag.")
         set(CMAKE_Fortran_FLAGS "${CMAKE_Fortran_FLAGS} -ffree-line-length-none")
+        if(CMAKE_${lang}_COMPILER_VERSION VERSION_GREATER 10)
+            MESSAGE(STATUS "Detected gfortran >= 10, adding -std=legacy compiler flag.")
+            set(CMAKE_Fortran_FLAGS "${CMAKE_Fortran_FLAGS} -std=legacy")
+        endif()
         break()
     endif()
 endforeach()

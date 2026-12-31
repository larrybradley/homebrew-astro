class Dophot < Formula
  desc "PSF-fitting photometry"
  homepage "https://github.com/M1TDoPHOT/DoPHOT_C"
  url "https://github.com/M1TDoPHOT/DoPHOT_C/archive/d434662e918854d96eb8d607506a433cd2ff7a48.tar.gz"
  version "4.2"
  sha256 "8c0e771059ce52f826f494f5d1502af84eaadf9c19aec96b5780605c58fe0038"

  livecheck do
    skip "Pinned to a commit because upstream has no tagged releases"
  end

  depends_on "cfitsio"

  patch do
    # fix Makefile paths
    url "https://gist.githubusercontent.com/larrybradley/61ca756641cca8696910/raw/1329c11ed1148684834d0bf66e695774d420eb74/dophot_makefile.patch"
    sha256 "5f1724045af8f0210f0d20c07d282d80ad41bddbc53e44669b4da7e805b0b4b5"
  end

  def install
    system "make", "dophot"
    bin.install "working_data/dophot"
    pkgshare.install "working_data/param_default_c"
    pkgshare.install "verif_data/pm"
    pkgshare.install "verif_data/J0159.8.chip_01.fits"
    pkgshare.install "verif_data/obj_in_J0159.8.chip_01"
  end

  test do
    # Run the upstream verification example. dophot exits with status 1
    # even after a successful run.
    cp pkgshare.children, testpath
    output = pipe_output(bin/"dophot", "pm\n", 1)
    assert_match "Welcome to DoPHOT v #{version}", output
    assert_path_exists testpath/"obj_out_J0159.8.chip_01"
  end
end

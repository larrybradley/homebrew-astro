class Fitsverify < Formula
  desc "Check if a FITS file adheres to the FITS standard"
  homepage "https://heasarc.gsfc.nasa.gov/docs/software/ftools/fitsverify/"
  url "https://heasarc.gsfc.nasa.gov/docs/software/ftools/fitsverify/fitsverify-4.22.tar.gz"
  sha256 "6c45e803a7e0edbcb7d13918615bae6361d2b333c292b849c509ec9bebdb18b4"

  livecheck do
    url :homepage
    regex(/href=.*?fitsverify[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  keg_only "cfitsio also installs a fitsverify executable"

  depends_on "cfitsio"

  def install
    system ENV.cc,
           "-o",
           "fitsverify",
           "ftverify.c",
           "fvrf_data.c",
           "fvrf_file.c",
           "fvrf_head.c",
           "fvrf_key.c",
           "fvrf_misc.c",
           "-DSTANDALONE",
           "-lcfitsio",
           "-lm"
    bin.install "fitsverify"
    prefix.install "README"
  end

  test do
    cards = [
      "SIMPLE  =                    T",
      "BITPIX  =                    8",
      "NAXIS   =                    0",
      "END",
    ]
    (testpath/"test.fits").write cards.map { |card| card.ljust(80) }.join.ljust(2880)
    assert_match "0 warning(s) and 0 error(s)", shell_output("#{bin}/fitsverify test.fits")
  end
end

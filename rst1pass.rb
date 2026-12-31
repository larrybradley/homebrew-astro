class Rst1pass < Formula
  desc "Fit ePSFs to Roman images"
  homepage "https://www.stsci.edu/~jayander/RST1PASS/"
  url "https://www.stsci.edu/~jayander/RST1PASS/CODE/RST1PASS/rst1pass.2026.12.23C.tar"
  version "2026.12.23C"
  sha256 "bafe78ffb6d7c1dd110e5efce70faeff4a5a048bafb34aa40ee995cf7f4c049a"

  livecheck do
    url "https://www.stsci.edu/~jayander/RST1PASS/CODE/RST1PASS/"
    regex(/href=.*?rst1pass[._-]v?(\d{4}(?:\.\d+)+[A-Z]?)\.t/i)
  end

  depends_on "gcc" # for gfortran

  resource "asdf2fits" do
    url "https://www.stsci.edu/~jayander/RST1PASS/CODE/ASDF2FITS/asdf2fits.2026.11.30.tar"
    sha256 "5538eabce63d05ea1446ebe5bc2547fbd863b76d48465e5c98eb2b525c0c9d31"

    livecheck do
      url "https://www.stsci.edu/~jayander/RST1PASS/CODE/ASDF2FITS/"
      regex(/href=.*?asdf2fits[._-]v?(\d{4}(?:\.\d+)+[A-Z]?)\.t/i)
    end
  end

  resource "rd2x" do
    url "https://www.stsci.edu/~jayander/RST1PASS/CODE/WCS_TOOLS/rd2x.f"
    sha256 "dc61ca384e6eb20289c086e560758cffb14d27c28585e78d1b56f945c5cbd2f5"
  end

  resource "rd2y" do
    url "https://www.stsci.edu/~jayander/RST1PASS/CODE/WCS_TOOLS/rd2y.f"
    sha256 "fb87670b139648c697c3359fb8cc16eaf77b675fed4c60633eca66175d429cc9"
  end

  resource "xy2d" do
    url "https://www.stsci.edu/~jayander/RST1PASS/CODE/WCS_TOOLS/xy2d.f"
    sha256 "27dea8fcb3f94e8c0717665b96bcff7dc608594b3e1dfd2ecb531d0b45811e4b"
  end

  resource "xy2r" do
    url "https://www.stsci.edu/~jayander/RST1PASS/CODE/WCS_TOOLS/xy2r.f"
    sha256 "7c45ace7f57c10e3395614b802670ee06565b1693bfc93fc0094eba1264671d4"
  end

  def install
    system "gfortran", "rst1pass.F",
           "02.ASDF_TOOLS/asdf_uncompress_lz4_f90.f90",
           "02.ASDF_TOOLS/asdf_uncompress_lz4_c.c",
           "02.ASDF_TOOLS/readasdf_r4.f",
           "-o", "rst1pass"
    bin.install "rst1pass"

    resource("asdf2fits").stage do
      system "gfortran", *Dir["asdf2fits*.F"],
             "asdf_uncompress_lz4_f90.f90",
             "asdf_uncompress_lz4_c.c",
             "-o", "asdf2fits"
      bin.install "asdf2fits"
    end

    # These are Fortran functions, not programs, so install the source.
    %w[rd2x rd2y xy2d xy2r].each do |name|
      resource(name).stage { (pkgshare/"wcs_tools").install "#{name}.f" }
    end
  end

  def caveats
    <<~EOS
      The WCS tools (rd2x, rd2y, xy2d, xy2r) are Fortran functions to compile
      into your own programs. Their source files are in
        #{opt_pkgshare}/wcs_tools

      They need the _PI_ macro to be defined, for example
        gfortran -cpp -D_PI_=3.141592653589793d0 prog.f #{opt_pkgshare}/wcs_tools/*.f
    EOS
  end

  test do
    assert_match "REQUIRED", shell_output(bin/"rst1pass")
    assert_match "asdf-to-fits converter", shell_output(bin/"asdf2fits")

    # Round trip a position through the tangent plane.
    (testpath/"test.f90").write <<~FORTRAN
      program test
        real*8, external :: rd2x, rd2y, xy2r, xy2d
        real*8 :: x, y
        x = rd2x(10.1d0, 20.1d0, 10d0, 20d0)
        y = rd2y(10.1d0, 20.1d0, 10d0, 20d0)
        print '(2f9.4)', xy2r(x, y, 10d0, 20d0), xy2d(x, y, 10d0, 20d0)
      end program
    FORTRAN
    system "gfortran", "-cpp", "-D_PI_=3.141592653589793d0", "test.f90",
           *Dir[pkgshare/"wcs_tools/*.f"], "-o", "test"
    assert_match "10.1000  20.1000", shell_output("./test")
  end
end

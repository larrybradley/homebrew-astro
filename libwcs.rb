class Libwcs < Formula
  desc "Library for using World Coordinate Systems (WCS) in astronomical images"
  homepage "http://tdc-www.harvard.edu/wcstools/"
  url "http://tdc-www.harvard.edu/software/wcstools/wcstools-3.9.7.tar.gz"
  sha256 "525f6970eb818f822db75c1526b3122b1af078affa572dce303de37df5c7b088"

  livecheck do
    url :homepage
    regex(/href=.*?wcstools[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  conflicts_with "wcslib", because: "both install `lib/libwcs.a`"

  def install
    cd "libwcs" do
      system "make"
      lib.install "libwcs.a"
      include.install Dir["*.h"]
    end
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include "wcs.h"

      int main(void) {
        double ra = 0.0, dec = 0.0;
        wcscon(WCS_J2000, WCS_GALACTIC, 0.0, 0.0, &ra, &dec, 2000.0);
        printf("%.2f %.2f\\n", ra, dec);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lwcs", "-lm", "-o", "test"
    assert_match "96.34 -60.19", shell_output("./test")
  end
end

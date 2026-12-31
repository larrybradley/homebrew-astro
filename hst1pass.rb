class Hst1pass < Formula
  desc "Fit ePSFs to HST images"
  homepage "https://www.stsci.edu/~jayander/HST1PASS/"
  url "https://www.stsci.edu/~jayander/HST1PASS/CODE/hst1pass/hst1pass.2026.11.20_v2c.F"
  version "2026.11.20"
  sha256 "ca5030815122b79fe168994112af1ffe0015fc4473bcb9fc320bf75cede3511b"

  livecheck do
    url "https://www.stsci.edu/~jayander/HST1PASS/CODE/hst1pass/"
    regex(/href=.*?hst1pass[._-]v?(\d{4}(?:\.\d+)+)_v\w+\.F/i)
  end

  depends_on "gcc" # for gfortran

  def install
    system "gfortran", File.basename(stable.url), "-o", "hst1pass"
    bin.install "hst1pass"
  end

  test do
    system bin/"hst1pass"
  end
end

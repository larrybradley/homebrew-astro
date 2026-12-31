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

  def install
    system "gfortran", "rst1pass.F",
           "02.ASDF_TOOLS/asdf_uncompress_lz4_f90.f90",
           "02.ASDF_TOOLS/asdf_uncompress_lz4_c.c",
           "02.ASDF_TOOLS/readasdf_r4.f",
           "-o", "rst1pass"
    bin.install "rst1pass"
  end

  test do
    assert_match "REQUIRED", shell_output(bin/"rst1pass")
  end
end

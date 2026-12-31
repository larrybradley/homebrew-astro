class Ds9 < Formula
  desc "Astronomical imaging and data visualization - X11 version"
  homepage "https://sites.google.com/cfa.harvard.edu/saoimageds9/home"
  url "https://ds9.si.edu/download/darwin_universal/ds9.macos-universal.8.8.1.tar.gz"
  sha256 "ad8d4dd4e30a242ac3dd1b74fe361a0deba76ad85a6b0f9d3cd6add1f865df58"

  def install
    bin.install "ds9", "ds9.zip"
  end

  test do
    system "ds9"
  end
end

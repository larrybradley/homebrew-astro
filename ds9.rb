class Ds9 < Formula
  desc "Astronomical imaging and data visualization - X11 version"
  homepage "https://sites.google.com/cfa.harvard.edu/saoimageds9/home"
  url "https://ds9.si.edu/download/darwin_universal/ds9.macos-universal.8.8.1.tar.gz"
  sha256 "ad8d4dd4e30a242ac3dd1b74fe361a0deba76ad85a6b0f9d3cd6add1f865df58"

  livecheck do
    url "https://ds9.si.edu/download/darwin_universal/"
    regex(/href=.*?ds9\.macos-universal\.(\d+(?:\.\d+)+)\.t/i)
  end

  def install
    # ds9 looks for ds9.zip next to its own executable and does not
    # resolve symlinks, so bin gets a wrapper script instead of a symlink.
    libexec.install "ds9", "ds9.zip"
    bin.write_exec_script libexec/"ds9"
  end

  def caveats
    <<~EOS
      This build of ds9 is an X11 application and requires XQuartz:

      $ brew install --cask xquartz
    EOS
  end

  test do
    system bin/"ds9", "-version"
  end
end

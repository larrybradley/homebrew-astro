class Cosmic < Formula
  desc "Calculate cosmological distances and timescales"
  ## homepage "https://www.kempner.net/code.php#cosmic"
  homepage "https://github.com/joshkempner/Cosmic"
  url "https://github.com/joshkempner/Cosmic/archive/f984ed13496990da43b5e104a024ecf4ec7f4112.tar.gz"
  version "2.1.0"
  sha256 "aeef1f76b37e554c132126f5e8f186d22e125fccc5b9b95b7e798a572dbd3a47"

  livecheck do
    skip "Pinned to a commit because upstream has no tagged releases"
  end

  # change default cosmology to (H, O_m, O_l) = (0.7, 0.3, 0.7)
  patch :DATA

  def install
    system "make", "all"
    bin.install "cosmic"
    prefix.install "README", "LICENSE"
  end

  test do
    output = shell_output("#{bin}/cosmic z=1 quiet=yes prompt=no")
    assert_match "H_0 = 70, Omega_m = 0.3, Omega_L = 0.7", output
  end
end


__END__
diff --git a/cosmic.cc b/cosmic.cc
index f2a7aea..e4f86dd 100644
--- a/cosmic.cc
+++ b/cosmic.cc
@@ -42,9 +42,9 @@ void help()
 {
   cout << "Usage: cosmic [options]\n"
        << "Options:\n"
-       << "   h=value      - value of H nought (default = 71)\n"
-       << "   m=value      - value of Omega matter (default = 0.27)\n"
-       << "   l=value      - value of Omega Lambda (default = 0.73)\n"
+       << "   h=value      - value of H nought (default = 70)\n"
+       << "   m=value      - value of Omega matter (default = 0.30)\n"
+       << "   l=value      - value of Omega Lambda (default = 0.70)\n"
        << "   z=value      - single redshift for quick mode\n"
        << "   quiet=yes    - suppress copyright message\n"
        << "   prompt=no    - don't prompt for cosmological parameters\n"
@@ -170,9 +170,9 @@ int main(int argc, char** argv)
     bflags["version"] = false;
     sflags["batch"] = "";
     sflags["outfile"] = "cosmic.out";
-    fflags["h"] = 71;
-    fflags["m"] = 0.27;
-    fflags["l"] = 0.73;
+    fflags["h"] = 70;
+    fflags["m"] = 0.30;
+    fflags["l"] = 0.70;
     fflags["z"] = -1;

     // process arguments

class Ff < Formula
  desc "Find files (ff) by name"
  homepage "https://github.com/larrybradley/ff"
  url "https://github.com/larrybradley/ff/archive/15cdc5fba3dee8ae8f3555ddb26628a922e4199d.tar.gz"
  version "0.1.8"
  sha256 "0636d0d8b167af2ae1464e69c765a525311e901de300d6176bbb97b3a5e5cdd6"
  head "https://github.com/larrybradley/ff.git", branch: "main"

  livecheck do
    skip "Pinned to a commit because upstream has no tagged releases"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ff --version")
  end
end

class Lshn < Formula
  desc "Terminal Hacker News reader: stories, articles and comments on one screen"
  homepage "https://github.com/sanford/lshn"
  url "https://github.com/sanford/lshn/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "44335f22bf0780e446eb23eda33e3cd94f37dec363249b65e032b32076b78003"
  license "GPL-3.0-or-later"
  head "https://github.com/sanford/lshn.git", branch: "main"

  bottle do
    root_url "https://github.com/sanford/homebrew-tap/releases/download/lshn-0.7.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6d71a3b485c46e33be3e5559b16df07e2f39235b3e1a3d5f719cbf50c5de558b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a2f2149b10a6b5bf9cc53b596fd7f09c6c3622898980dcbdb7425cd619de7f40"
    sha256 cellar: :any,                 x86_64_linux:  "cb06e02779968201e740d0add9e9ba01f98bef46c98416f79334512f146a876c"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"lshn", "--completions")
    (man1/"lshn.1").write Utils.safe_popen_read(bin/"lshn", "--man")
  end

  test do
    assert_match "lshn #{version}", shell_output("#{bin}/lshn --version")
    assert_match "Read Hacker News in the terminal", shell_output("#{bin}/lshn --help")
  end
end

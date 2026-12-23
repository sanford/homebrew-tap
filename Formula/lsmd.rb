class Lsmd < Formula
  desc "Terminal-friendly Markdown (.md) reader built for navigating large projects"
  homepage "https://github.com/sanford/lsmd"
  url "https://github.com/sanford/lsmd/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "0c28a35216916f52bdb4f6037a21794c72d2def13354d2df02c449a3c30cef7a"
  license "GPL-3.0-or-later"
  head "https://github.com/sanford/lsmd.git", branch: "main"

  bottle do
    root_url "https://github.com/sanford/homebrew-tap/releases/download/lsmd-0.11.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "82d2050b1b59c181f962de8a8ef0c9a92109cac8713a047f94be24bad97f4699"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f0bd2d0cd37d26ba58473a08b2e1c915d6f1bcf571d49d720ae7f33f52265c55"
    sha256 cellar: :any,                 x86_64_linux:  "500e76a335a4cf88dc94311fa0eacb7ef150081252f3dca879d08c9bb5832a4b"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"lsmd", "--completions")
    (man1/"lsmd.1").write Utils.safe_popen_read(bin/"lsmd", "--man")
  end

  test do
    assert_match "lsmd #{version}", shell_output("#{bin}/lsmd --version")
    (testpath/"doc.md").write "# Hello\n\n| a | b |\n|---|---|\n| 1 | 2 |\n"
    output = shell_output("#{bin}/lsmd --plain #{testpath}/doc.md")
    assert_match "Hello", output
    assert_match "│ 1 │ 2 │", output
    assert_match "--edit-config", shell_output("#{bin}/lsmd --completions zsh")
  end
end

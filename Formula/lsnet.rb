class Lsnet < Formula
  desc "Fast, zero-config LAN scanner that identifies what each device is"
  homepage "https://github.com/sanford/lsnet"
  url "https://github.com/sanford/lsnet/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "47c82f9ea16e2b1cfc5aaf47c8091c9f5dc5cbc4cefd3cae347081f9b7626ca1"
  license "GPL-3.0-or-later"

  bottle do
    root_url "https://github.com/sanford/homebrew-tap/releases/download/lsnet-0.16.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a08306a6f50fa99411eb86f9431ec1a16f7a7ca8b0718815c9e00b7c89b68a27"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "48350f999322f75b40badc9104492d9e1fbe9212d4bc1cc47158f1c8cdecb51c"
    sha256 cellar: :any,                 x86_64_linux:  "c308d3b92816f1206eb6e47474de5727ec7f7234fafbaaf4d986de04d9ba25e6"
  end

  head do
    url "https://github.com/sanford/lsnet.git", branch: "main"
    depends_on "rust" => :build
  end

  # On Apple silicon, install the release's signed and notarized binary:
  # macOS only shares the ARP table with signed programs, so it sees MAC
  # addresses and silent devices without sudo.
  on_macos do
    on_arm do
      url "https://github.com/sanford/lsnet/releases/download/v0.16.0/lsnet-macos-arm64.tar.gz"
      sha256 "496c8615125eca94f39d6bf8544cd90b8e67f6aba366d18309f433ce834d4ac1"
    end
    on_intel do
      depends_on "rust" => :build
    end
  end

  on_linux do
    depends_on "rust" => :build
  end

  def install
    if OS.mac? && Hardware::CPU.arm? && !build.head?
      bin.install "lsnet"
    else
      system "cargo", "install", *std_cargo_args
    end
  end

  def caveats
    return if OS.mac? && Hardware::CPU.arm? && !build.head?

    <<~EOS
      lsnet works without root. To also see MAC addresses and vendors, and to
      find devices with no open ports, run it with sudo:
        sudo lsnet
    EOS
  end

  test do
    assert_match "lsnet #{version}", shell_output("#{bin}/lsnet --version")
    assert_match "Print results as JSON", shell_output("#{bin}/lsnet --help")
    # A made-up network: no packets sent, nothing written.
    assert_match "Apple TV 4K", shell_output("#{bin}/lsnet --demo --list")
  end
end

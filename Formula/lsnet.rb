class Lsnet < Formula
  desc "Fast, zero-config LAN scanner that identifies what each device is"
  homepage "https://github.com/sanford/lsnet"
  url "https://github.com/sanford/lsnet/archive/refs/tags/v0.15.2.tar.gz"
  sha256 "64d8256f41e9d93a75cce1bc429fef8f8403f1afb64ece0d90265a27df1c4d2e"
  license "GPL-3.0-or-later"

  bottle do
    root_url "https://github.com/sanford/homebrew-tap/releases/download/lsnet-0.15.2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "76d4c9fbad160f83bfaf835db983920bc76f06e40a7d0f1d4aa0a2590bb2b9aa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "06cdcbebcaf081475456745de89be3f5c23d5bd6795a952a6f1f869168cb4920"
    sha256 cellar: :any,                 x86_64_linux:  "50a4e992dab653d85a89a874686acb39c021fcb80d7919b9b379259f9f280577"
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
      url "https://github.com/sanford/lsnet/releases/download/v0.15.2/lsnet-macos-arm64.tar.gz"
      sha256 "4b87d46de6036306b4183151c660bb347652c2509269c83b71fc406ac23f308b"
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

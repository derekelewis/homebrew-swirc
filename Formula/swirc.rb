class Swirc < Formula
  desc "Minimalistic, modern Swift-based ircII-style IRC client with few dependencies"
  homepage "https://github.com/derekelewis/swirc"
  url "https://github.com/derekelewis/swirc/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "57dd4c809bfeb9c9c7223f92c4a591655c55eabcedb8e1db4d525110bff2c26d"
  license "GPL-3.0-or-later"

  head do
    url "https://github.com/derekelewis/swirc.git", branch: "main"

    uses_from_macos "swift" => :build
  end

  on_macos do
    # swirc runs on macOS 26 or later. Building it with --HEAD needs Swift 6.4: Xcode 27 or
    # its Command Line Tools, which need macOS 26.6 or later.
    depends_on macos: :tahoe
  end

  # The release's prebuilt binary: universal on macOS, and statically linked on Linux, so it
  # runs on any distribution. Only --HEAD builds from source.
  resource "binary" do
    on_macos do
      url "https://github.com/derekelewis/swirc/releases/download/v0.2.0/swirc-macos-universal.tar.gz"
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
    on_linux do
      on_intel do
        url "https://github.com/derekelewis/swirc/releases/download/v0.2.0/swirc-linux-x86_64.tar.gz"
        sha256 "2a5abaa9e05c37bc217481f13965c030e25a6afa1b79288bd57869fd347270d5"
      end
      on_arm do
        url "https://github.com/derekelewis/swirc/releases/download/v0.2.0/swirc-linux-aarch64.tar.gz"
        sha256 "5ff9a118de2e9d0dd84cdef95bc9332702b6bfad52db3f4b5f9a03e16f7222ef"
      end
    end
  end

  def install
    if build.stable?
      resource("binary").stage { bin.install "swirc" }
    else
      args = std_swift_args
      if OS.mac?
        # Swift Build, the default engine in SwiftPM 6.4, runs compiler tasks with a reset
        # environment, which breaks Homebrew's compiler shims. Have it call the system
        # compilers directly.
        ENV["CC"] = DevelopmentTools.locate("clang").to_s
        ENV["CXX"] = DevelopmentTools.locate("clang++").to_s
      end
      system "swift", "build", "--product", "swirc", *args
      bin_path = Utils.safe_popen_read("swift", "build", "--show-bin-path", *args).chomp
      bin.install "#{bin_path}/swirc"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/swirc --version") unless version.head?

    (testpath/"config.toml").write shell_output("#{bin}/swirc --sample-config")
    assert_match "OK", shell_output("#{bin}/swirc --check-config --config #{testpath}/config.toml")
  end
end

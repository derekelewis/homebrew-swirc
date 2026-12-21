class Swirc < Formula
  desc "Minimalistic, modern Swift-based ircII-style IRC client with few dependencies"
  homepage "https://github.com/derekelewis/swirc"
  url "https://github.com/derekelewis/swirc/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "c3c6cd2e5ec44d8b51d6487e072541acb325aa7afcbf70146e468801ada407a8"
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
      url "https://github.com/derekelewis/swirc/releases/download/v0.2.1/swirc-macos-universal.tar.gz"
      sha256 "570107265496075ac6a465ae7939264cb7b230c1bdc0f06a8c9e3d9eed6003b8"
    end
    on_linux do
      on_intel do
        url "https://github.com/derekelewis/swirc/releases/download/v0.2.1/swirc-linux-x86_64.tar.gz"
        sha256 "b61df5573f9445694c866f343c35a88ae3ef9c9313d1d0d644f6fb52882d00ed"
      end
      on_arm do
        url "https://github.com/derekelewis/swirc/releases/download/v0.2.1/swirc-linux-aarch64.tar.gz"
        sha256 "1746200f59db5b5ef0dcf779a0713a192d7d44848725a22c7077dfedf8588d4d"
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

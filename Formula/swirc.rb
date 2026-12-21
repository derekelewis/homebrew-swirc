class Swirc < Formula
  desc "Minimalistic, modern Swift-based ircII-style IRC client with few dependencies"
  homepage "https://github.com/derekelewis/swirc"
  url "https://github.com/derekelewis/swirc/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "d4ebeb8b0c7599c6e5c6ad6ecdaf217c7c287e402d1f17e7bd01c7aa6104ed69"
  license "GPL-3.0-or-later"

  head do
    url "https://github.com/derekelewis/swirc.git", branch: "main"

    uses_from_macos "swift" => :build
  end

  on_macos do
    # swirc runs on macOS 26 or later. Building it needs Swift 6.4: Xcode 27 or its
    # Command Line Tools, which need macOS 26.6 or later.
    depends_on macos: :tahoe
  end

  # Linux installs the release's statically linked binary, which runs on any distribution.
  resource "binary" do
    on_linux do
      on_intel do
        url "https://github.com/derekelewis/swirc/releases/download/v0.1.1/swirc-linux-x86_64.tar.gz"
        sha256 "c36dc8c35a3178e76ba58ab4a7ca847e902a40b449bf22dddf62cd9b208ddcfd"
      end
      on_arm do
        url "https://github.com/derekelewis/swirc/releases/download/v0.1.1/swirc-linux-aarch64.tar.gz"
        sha256 "7c86645aced58c9e864939f629b7ca7eee3ac9049cabdf03bd8ffabb566bbbbd"
      end
    end
  end

  def install
    if OS.linux? && build.stable?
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

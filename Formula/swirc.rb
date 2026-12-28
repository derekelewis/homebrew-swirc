class Swirc < Formula
  desc "Minimalistic, modern Swift-based ircII-style IRC client with few dependencies"
  homepage "https://github.com/derekelewis/swirc"
  url "https://github.com/derekelewis/swirc/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "6b35c13e2c30916b5550091f8a236983773f19df43f30d9eafbb090a936f27e9"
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
      url "https://github.com/derekelewis/swirc/releases/download/v0.4.1/swirc-macos-universal.tar.gz"
      sha256 "f443f662dd0992565a20ae86f71220837e3a68044d5df57135c80dc2c83f3cfd"
    end
    on_linux do
      on_intel do
        url "https://github.com/derekelewis/swirc/releases/download/v0.4.1/swirc-linux-x86_64.tar.gz"
        sha256 "eb9bfc06480c107b919eb5bd837912a7fe40880147061dcb510574d9d0319b6c"
      end
      on_arm do
        url "https://github.com/derekelewis/swirc/releases/download/v0.4.1/swirc-linux-aarch64.tar.gz"
        sha256 "ce3adaeb72ee35b3690db5a29e111a06a235c6ef160de03aa01cc06664d07795"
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

class Swirc < Formula
  desc "Minimalistic, modern Swift-based ircII-style IRC client with few dependencies"
  homepage "https://github.com/derekelewis/swirc"
  url "https://github.com/derekelewis/swirc/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "3eca4a29f33f4bc0d363fbe15eb1de0e4190b1489975886035d98435b2e04d7a"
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
      url "https://github.com/derekelewis/swirc/releases/download/v0.3.0/swirc-macos-universal.tar.gz"
      sha256 "0de3d33aed933a58b53a0fdbb04a02c4b7a00ceb5caef42ea916089315b1ea5e"
    end
    on_linux do
      on_intel do
        url "https://github.com/derekelewis/swirc/releases/download/v0.3.0/swirc-linux-x86_64.tar.gz"
        sha256 "fa7fc0fd1128cb7d6a131b61827312961b5f2beef7f481461fb554cdfd9da719"
      end
      on_arm do
        url "https://github.com/derekelewis/swirc/releases/download/v0.3.0/swirc-linux-aarch64.tar.gz"
        sha256 "2b54f328ea1de56d4f8436cd532549054857c75e431d3304fc607a6df849c7c9"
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

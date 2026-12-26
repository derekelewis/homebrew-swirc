class Swirc < Formula
  desc "Minimalistic, modern Swift-based ircII-style IRC client with few dependencies"
  homepage "https://github.com/derekelewis/swirc"
  url "https://github.com/derekelewis/swirc/archive/refs/tags/v0.2.2.tar.gz"
  sha256 "d820c44635934dd9a3eb55664bec7bbb865c98caa4d2cb09fd2cf5eefd2612e8"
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
      url "https://github.com/derekelewis/swirc/releases/download/v0.2.2/swirc-macos-universal.tar.gz"
      sha256 "a3ac52f186386940c068969534ab8b0ac82b3609c5ec2197a9a5c403accabcb0"
    end
    on_linux do
      on_intel do
        url "https://github.com/derekelewis/swirc/releases/download/v0.2.2/swirc-linux-x86_64.tar.gz"
        sha256 "629de0e1939840f3995157788a602fe79264282a79942e2dd21035b393783e6c"
      end
      on_arm do
        url "https://github.com/derekelewis/swirc/releases/download/v0.2.2/swirc-linux-aarch64.tar.gz"
        sha256 "3692cade5faa312b258c084ab3b33dc3eabad560a129307d5c0a2694fe6af9b3"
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

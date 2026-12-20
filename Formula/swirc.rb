class Swirc < Formula
  desc "Terminal IRC client written in Swift"
  homepage "https://github.com/derekelewis/swirc"
  url "https://github.com/derekelewis/swirc/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "68596c506d1793f62ef725b9bf6d565c9a7e0bc31189172c74fd8780e9e44b67"
  license "GPL-3.0-or-later"
  head "https://github.com/derekelewis/swirc.git", branch: "main"

  # swirc targets macOS 27 and needs Swift 6.4, which the macOS 27 Command Line Tools
  # (or Xcode 27) provide. Homebrew already requires those tools on macOS 27.
  depends_on macos: :golden_gate

  uses_from_macos "swift" => :build

  def install
    # Swift Build, the default engine in SwiftPM 6.4, runs compiler tasks with a reset environment,
    # which breaks Homebrew's compiler shims. Have it call the system compilers directly.
    ENV["CC"] = DevelopmentTools.locate("clang").to_s
    ENV["CXX"] = DevelopmentTools.locate("clang++").to_s

    system "swift", "build", "--product", "swirc", *std_swift_args
    bin_path = Utils.safe_popen_read("swift", "build", "--show-bin-path", *std_swift_args).chomp
    bin.install "#{bin_path}/swirc"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/swirc --version") unless version.head?

    (testpath/"config.toml").write shell_output("#{bin}/swirc --sample-config")
    assert_match "OK", shell_output("#{bin}/swirc --check-config --config #{testpath}/config.toml")
  end
end

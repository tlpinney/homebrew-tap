class Runbare < Formula
  desc "Bare-metal LLM micro-VM runtime for Apple Silicon (Metal/HVF) and Linux (/dev/kvm)"
  homepage "https://github.com/tlpinney/runbare"
  version "0.1.16"
  license any_of: ["MIT", "Apache-2.0"]

  # On macOS (Apple Silicon), all binaries are signed with the maintainer's Developer ID
  # and notarized by Apple. SHA-256s match the release's maintainer-signed SHA256SUMS.
  on_macos do
    on_arm do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.16/runbare-darwin-arm64.tar.gz"
      sha256 "d314df8d8b5594d723d749966861d81a646ac39f76b138e9840f5ad67e038073"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.16/runbare-linux-arm64.tar.gz"
      sha256 "1a1711f53c8097ee466592076038b0cb5bc173d2b803d7386f3c02444251cc37"
    end
    on_intel do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.16/runbare-linux-amd64.tar.gz"
      sha256 "f76f555d39327e0cd455448986005b28e089bec2f338a6d52c04a7e4a097aa98"
    end
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  def install
    bin.install "bare"
    runtime_dir = libexec/"runbare"
    runtime_dir.mkpath
    %w[bared bare-shim-hvf bare-shim-inkling2 bare-shim-kvm].each do |helper|
      runtime_dir.install helper if File.exist?(helper)
    end
    generate_completions_from_executable(bin/"bare", "completions")
  end

  def caveats
    <<~EOS
      To install and start the background daemon (bared):
        bare service install
        bare pull qwen3-4b
        bare bench qwen3-4b
    EOS
  end

  test do
    assert_match "bare #{version}", shell_output("#{bin}/bare --version")
    assert_predicate libexec/"runbare/bared", :executable?
  end
end

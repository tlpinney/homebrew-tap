class Runbare < Formula
  desc "Bare-metal LLM micro-VM runtime for Apple Silicon (Metal/HVF) and Linux (/dev/kvm)"
  homepage "https://github.com/tlpinney/runbare"
  version "0.1.20"
  license any_of: ["MIT", "Apache-2.0"]

  # On macOS (Apple Silicon), all binaries are signed with the maintainer's Developer ID
  # and notarized by Apple. SHA-256s match the release's maintainer-signed SHA256SUMS.
  on_macos do
    on_arm do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.20/runbare-darwin-arm64.tar.gz"
      sha256 "ec7406f38e3d7f21d87ee402711a61fef7da0b12fdc970d4d5bcb8158e7f349c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.20/runbare-linux-arm64.tar.gz"
      sha256 "0ea5b24bae11ec53f8eeacdd8b64a780141a9934ab850d1913945259c59bf52d"
    end
    on_intel do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.20/runbare-linux-amd64.tar.gz"
      sha256 "6f8c0e9afd1447c47ec5bc89fea0d300e9a277afa83b208151cd2426b3631794"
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
    %w[bared bare-shim-hvf bare-shim-gguf bare-shim-kvm].each do |helper|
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

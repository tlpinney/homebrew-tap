class Runbare < Formula
  desc "Bare-metal LLM micro-VM runtime for Apple Silicon (Metal/HVF) and Linux (/dev/kvm)"
  homepage "https://github.com/tlpinney/runbare"
  version "0.1.19"
  license any_of: ["MIT", "Apache-2.0"]

  # On macOS (Apple Silicon), all binaries are signed with the maintainer's Developer ID
  # and notarized by Apple. SHA-256s match the release's maintainer-signed SHA256SUMS.
  on_macos do
    on_arm do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.19/runbare-darwin-arm64.tar.gz"
      sha256 "2d15caf21e6f5ed207b878254e574c6cc71eb3163f2f539e37aedcadc3086559"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.19/runbare-linux-arm64.tar.gz"
      sha256 "cc7a9ce4a02f497e916e1e4ed103e03d88dba7e76ee92b215c62ae2edff19801"
    end
    on_intel do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.19/runbare-linux-amd64.tar.gz"
      sha256 "9fc7f8ee57c6d8fcdbf093fcc1104fae0c45f339eb9d2663b8d8ac8c78f7248e"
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

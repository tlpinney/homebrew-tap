class Runbare < Formula
  desc "Small, open-source model server for Macs and NVIDIA GPUs"
  homepage "https://github.com/tlpinney/runbare"
  version "0.1.21"
  license any_of: ["MIT", "Apache-2.0"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  # On macOS (Apple Silicon), all binaries are signed with the maintainer's Developer ID
  # and notarized by Apple. SHA-256s match the release's maintainer-signed SHA256SUMS.
  on_macos do
    on_arm do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.21/runbare-darwin-arm64.tar.gz"
      sha256 "d04a92efbfd547e404beeccce15f6c74c94dd37ebf2249fb254dc06b26b7aee1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.21/runbare-linux-arm64.tar.gz"
      sha256 "88acb1b210ced6c2bcc14990850b68da6c9d0bd17d82bd6893d39eaa590dec18"
    end
    on_intel do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.21/runbare-linux-amd64.tar.gz"
      sha256 "87ca32d2fcd7a3a0f899d4e4d3c155fd5eac3cad15f82f37b5bee58ae3df6f01"
    end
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

class Runbare < Formula
  desc "Small, open-source model server for Macs and NVIDIA GPUs"
  homepage "https://github.com/tlpinney/runbare"
  version "0.1.22"
  license any_of: ["MIT", "Apache-2.0"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  # On macOS (Apple Silicon), all binaries are signed with the maintainer's Developer ID
  # and notarized by Apple. SHA-256s match the release's maintainer-signed SHA256SUMS.
  on_macos do
    on_arm do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.22/runbare-darwin-arm64.tar.gz"
      sha256 "76e54366226d11621a52f4506a8b1eac4d31b47caa7459b13dbf0317ebdac142"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.22/runbare-linux-arm64.tar.gz"
      sha256 "7f4f566a15334de0249f2fb53dffe4e3814b78530ff07a4cb9573f2680001493"
    end
    on_intel do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.22/runbare-linux-amd64.tar.gz"
      sha256 "f9bde72f6516b743e5eaa747b2bd8f0dc4ec8a3cc3a3f84b97d2af9ed1408837"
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

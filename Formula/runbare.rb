class Runbare < Formula
  desc "Bare-metal LLM micro-VM runtime for Apple Silicon (Metal/HVF) and Linux (/dev/kvm)"
  homepage "https://github.com/tlpinney/runbare"
  version "0.1.7"
  license any_of: ["MIT", "Apache-2.0"]

  # On macOS (Apple Silicon), all binaries are signed with the maintainer's Developer ID
  # and notarized by Apple. SHA-256s match the release's maintainer-signed SHA256SUMS.
  on_macos do
    on_arm do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.7/runbare-darwin-arm64.tar.gz"
      sha256 "2a2cdf83e71f06e9f8cfd38f71b78f3583e7ec6568fc049ab646a095a77f2780"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.7/runbare-linux-arm64.tar.gz"
      sha256 "74dbad37d916b9d21a6a70150bdafc92261b4b05e830bed13ffc588252298d9e"
    end
    on_intel do
      url "https://github.com/tlpinney/runbare/releases/download/v0.1.7/runbare-linux-amd64.tar.gz"
      sha256 "a1be712c0eb95b1c560cd85d61c00f093b003731438e8a7483c134569d9d7fb3"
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

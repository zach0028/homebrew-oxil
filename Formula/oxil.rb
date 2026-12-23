class Oxil < Formula
  desc "Low-level Rust and custom Metal LLM/VLM inference engine for Apple Silicon"
  homepage "https://oxil.dev"
  url "https://github.com/zach0028/oxil/archive/refs/tags/v0.2.6.tar.gz"
  sha256 "60fd3a3495bfe293f62d91c573b2dc48a39ae7638738772d562093915c0b6ca5"
  license "Apache-2.0"

  depends_on arch: :arm64
  depends_on :macos
  depends_on "rust" => :build
  depends_on "mlx"

  # Once bottles exist for a release (see .github/workflows/bottles.yml),
  # uncomment and fill in from the workflow output. Systems without a
  # matching bottle fall back to the source build below.
  #
  # bottle do
  #   root_url "https://github.com/zach0028/homebrew-oxil/releases/download/v0.2.6"
  #   sha256 arm64_sequoia: "<sha256 from bottles.yml>"
  # end

  def install
    # Compile-time libmlx discovery: build.rs otherwise probes the standard
    # Homebrew prefixes first, which are wrong on custom-prefix installs
    # (zach0028/oxil#52). Pointing MLX_DIR at this machine's mlx bakes the
    # local location into the link, so the binary resolves libmlx on its own.
    ENV["MLX_DIR"] = Formula["mlx"].opt_prefix

    system "cargo", "build", "--release", "--locked",
           "--bin", "oxil", "--bin", "oxil-server"
    bin.install "target/release/oxil"
    bin.install "target/release/oxil-server"
  end

  def caveats
    <<~EOS
      Note: requires Homebrew mlx >= 0.33.0 (`brew upgrade mlx`).

      Inspect your Mac's RAM tier and pick a matched profile (8 GB to 512 GB):
        oxil doctor
        oxil setup
        oxil models pull mistral5-lite   # 32 GB+ (26.0 GB FITQ 95B + Vision FP8 & Audio, 0 swap)
        oxil models pull mistral5-q2.5   # 48 GB+ (34.9 GiB FITQ 95B, 0 swap)
        oxil models pull glimmer-1.5     # 24 GB+ (Meta Muse Glimmer 1.5 30B + DFlash2)
        oxil models pull qwen3-4b        # 8-18 GB MacBook Air (2.8 GiB, zero libmlx)
        oxil models pull swift-qwen4     # 32 GB+ (Qwen4 35B-A3B, 1M TQ4 context)
        oxil start && oxil bench --eval --share   # Verified card -> https://oxil.dev/leaderboard
        oxil quantize --help                      # Native Metal 4 GPU FITQ quantizer
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oxil --version")
    assert_match "status=ok", shell_output("#{bin}/oxil-server --check-mlx")
  end
end
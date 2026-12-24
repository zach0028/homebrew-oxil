class Oxil < Formula
  desc "Low-level Rust and custom Metal LLM/VLM inference engine for Apple Silicon"
  homepage "https://oxil.dev"
  url "https://github.com/zach0028/oxil/releases/download/v0.2.10/oxil-v0.2.10-macos-arm64.tar.gz"
  sha256 "205db1c546438094ac93b58452b2908dd0205b25249540214be61bee09dea998"
  license "Apache-2.0"

  depends_on arch: :arm64
  depends_on :macos
  depends_on "mlx"

  def install
    bin.install "oxil"
    bin.install "oxil-server"
  end

  def caveats
    <<~EOS
      Note: Prebuilt binaries require Homebrew mlx >= 0.33.0 (`brew upgrade mlx`).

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
  end
end
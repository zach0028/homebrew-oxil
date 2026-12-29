class Oxil < Formula
  desc "Low-level Rust and custom Metal LLM/VLM inference engine for Apple Silicon"
  homepage "https://oxil.dev"
  url "https://github.com/zach0028/oxil/releases/download/v0.3.11/oxil-v0.3.11-macos-arm64.tar.gz"
  sha256 "954b80672efb16ea4330791b1ab6d1cab681d512f7015f3a56cff015a23da4a1"
  license "Apache-2.0"

  depends_on arch: :arm64
  depends_on :macos
  depends_on "mlx"

  def install
    bin.install "oxil"
    bin.install "oxil-server"
    bin.install "oxil-notch"
  end

  def caveats
    <<~EOS
      Note: Prebuilt binaries require Homebrew mlx >= 0.33.0 (`brew upgrade mlx`).

      Inspect your Mac's RAM tier and pick a matched profile (8 GB to 512 GB):
        oxil doctor
        oxil setup
        oxil models pull nemochonk-iq3_s # 48 GB+ (38.3 GB GGUF v3 GSQ-RCO 95B, 99.9% recovery)
        oxil models pull mistral5-lite   # 32 GB+ (26.0 GB FITQ 95B + Vision FP8 & Audio, 0 swap)
        oxil models pull mistral5-q2.5   # 48 GB+ (34.9 GiB FITQ 95B, 0 swap)
        oxil models pull glimmer-1.5     # 24 GB+ (Meta Muse Glimmer 1.5 30B + DFlash2)
        oxil models pull qwen3-4b        # 8-18 GB MacBook Air (2.8 GiB, zero libmlx)
        oxil models pull swift-qwen4     # 32 GB+ (Qwen4 35B-A3B, 1M TQ4; 6-bit fits 16/24/36 GB via HYPREX)
        oxil start && oxil notch         # Native MacBook / simulated external notch live HUD (HYPREX + Inkling)
        oxil bench --eval --share        # Verified card -> https://oxil.dev/leaderboard
        oxil quantize --help             # Native Metal 4 GPU FITQ quantizer
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oxil --version")
    assert_predicate bin/"oxil-notch", :executable?
  end
end

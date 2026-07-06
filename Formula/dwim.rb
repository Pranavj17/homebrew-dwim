class Dwim < Formula
  desc "Do What I Mean — local-LLM (MLX) shell command corrector (engine)"
  homepage "https://github.com/Pranavj17/dwim"
  url "https://github.com/Pranavj17/dwim/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "a7e1755fdb1ec6c3906ae9cc603a8cc75d3190c8576a11c861fbd93397996c87"
  license "MIT"

  def install
    # Python package under libexec; wrapper into libexec/bin, then a PATH shim
    # that bakes DWIM_LIBEXEC so `python -m dwim` resolves the package.
    libexec.install "dwim"
    (libexec/"bin").install "bin/dwim-engine"
    (bin/"dwim-engine").write_env_script libexec/"bin/dwim-engine",
      DWIM_LIBEXEC: libexec
  end

  def caveats
    <<~EOS
      dwim-engine needs a pip venv with MLX (Metal GPU) — Nix's mlx is CPU-only:
        python3 -m venv ~/.venvs/dwim
        ~/.venvs/dwim/bin/pip install mlx-lm 'transformers==5.5.4'
      Then source the zsh glue (files/zsh/dwim.zsh) for the `dwim` command.
    EOS
  end

  test do
    # Uses the test-only fake seam so it passes without the venv/model.
    out = shell_output("DWIM_FAKE_SUGGESTION='brew install pip' " \
                       "#{bin}/dwim-engine --cmd 'brw install pip' --exit 127")
    assert_equal "brew install pip", out.strip
  end
end

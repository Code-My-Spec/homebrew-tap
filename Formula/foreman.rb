# Foreman (macOS, Apple silicon): a board and Claude Code tools for a factory folder, with the harness it runs.
# The tarball is `just release` in the Foreman repo, packed from dist/foreman.
class Foreman < Formula
  desc "Board and Claude Code tools for a factory running on your machine"
  homepage "https://codemyspec.com"
  url "https://github.com/code-my-spec-customer-repos/foreman-f3716584/releases/download/v0.1.0/foreman-darwin-arm64.tar.gz"
  sha256 "3f58f3e5a78a940db6ac20dbc6a2d0b8a508ca33061a00aee2143507b3ebf46b"

  depends_on arch: :arm64

  def install
    libexec.install Dir["*"]
    # A wrapper, not a symlink, so Foreman finds its harness and page files beside itself.
    (bin/"foreman").write <<~SH
      #!/bin/bash
      exec "#{libexec}/foreman" "$@"
    SH
    chmod 0755, bin/"foreman"
  end

  def caveats
    <<~EOS
      In a folder that holds a factory:
        foreman
      Then in Claude Code:
        /plugin marketplace add Code-My-Spec/plugins
        /plugin install foreman@codemyspec
    EOS
  end

  test do
    assert_predicate libexec/"harness", :executable?
  end
end

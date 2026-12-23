# Foreman (macOS, Apple silicon): a board and Claude Code tools for a factory folder, with the harness it runs.
# The tarball is `just release` in the Foreman repo, packed from dist/foreman.
class Foreman < Formula
  desc "Board and Claude Code tools for a factory running on your machine"
  homepage "https://github.com/Code-My-Spec/foreman"
  url "https://github.com/Code-My-Spec/foreman/releases/download/v0.2.0/foreman-darwin-arm64.tar.gz"
  sha256 "5fc608aa604b898ee6c3b732ef912fb8afd103b71c9dce77de21401b017eef1b"
  license "Apache-2.0"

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

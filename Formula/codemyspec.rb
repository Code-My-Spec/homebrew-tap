# Homebrew formula for the CodeMySpec loop (macOS, Apple silicon).
#
# Installs the plain `mix release` tarball that `just package` builds (bundled
# ERTS, no Elixir/Erlang needed) and exposes it as the `workflow` command.
# A template: its url and sha256 are the only lines to fill in (`just release`
# fills https://github.com/Code-My-Spec/workflow/releases/download/v3.0.54/codemyspec-darwin-arm64.tar.gz and 11df1c917827be8cb26438297641ec6de2bbe6fe4579fd731451f4dc7da7636d and writes the result to the tap; see
# packaging/README.md). Homebrew reads the version from the url's v<version>.
class Codemyspec < Formula
  desc "CodeMySpec loop: runs agents on works, dials the CodeMySpec server"
  homepage "https://codemyspec.com"
  url "https://github.com/Code-My-Spec/workflow/releases/download/v3.0.54/codemyspec-darwin-arm64.tar.gz"
  sha256 "11df1c917827be8cb26438297641ec6de2bbe6fe4579fd731451f4dc7da7636d"

  depends_on arch: :arm64
  depends_on "git"
  depends_on "just"
  # The release's crypto NIF links Homebrew's OpenSSL.
  depends_on "openssl@3"

  def install
    # The tarball extracts to bin/, lib/, releases/, erts-*.
    libexec.install Dir["*"]
    # A wrapper, not a symlink, so the launcher resolves its root from libexec.
    (bin/"workflow").write <<~SH
      #!/bin/bash
      exec "#{libexec}/bin/workflow" "$@"
    SH
    chmod 0755, bin/"workflow"
  end

  service do
    run [opt_bin/"workflow", "start"]
    keep_alive true
    # launchd gives a bare PATH; the loop shells out to `claude`, `git` and `just`.
    environment_variables PATH: "#{HOMEBREW_PREFIX}/bin:#{Dir.home}/.local/bin:/usr/bin:/bin"
    log_path var/"log/codemyspec.log"
    error_log_path var/"log/codemyspec.log"
  end

  def caveats
    <<~EOS
      Sign the loop in to its server, once ~/.workflow/config.json names it:
        workflow sign-in

      Add each project from its repository; the running service picks it up:
        workflow add --server wss://SERVER/socket/websocket --project PROJECT-ID

      Install Claude Code (the `claude` command) yourself; brew does not provide it:
        curl -fsSL https://claude.ai/install.sh | bash
      then run `claude` once to sign in.

      The loop listens on 127.0.0.1:4010; set WORKFLOW_PORT to change it.
    EOS
  end

  test do
    assert_match "workflow", shell_output("#{bin}/workflow version")
  end
end

# Homebrew formula for Agent Recon
#
# This is a template. Before publishing to a tap:
#   1. Replace 1.2.2 with the release version (e.g. 1.0.0)
#   2. Replace 008cc55ff5c271f14b6f5a14de10d481eeeb80446c4eabc560608a9596614721 with the tarball SHA-256 hash
#   3. Replace https://registry.npmjs.org/agent-recon/-/agent-recon-1.2.2.tgz with the release tarball URL
#
# To test locally:
#   brew install --build-from-source ./agent-recon.rb

class AgentRecon < Formula
  desc "Real-time observability dashboard for Claude Code sessions"
  homepage "https://www.agent-recon.net"
  url "https://registry.npmjs.org/agent-recon/-/agent-recon-1.2.2.tgz"
  sha256 "008cc55ff5c271f14b6f5a14de10d481eeeb80446c4eabc560608a9596614721"
  license :cannot_represent  # Proprietary — see LICENSE file

  depends_on "node@22"

  def install
    # Install Node.js dependencies (production only)
    system "npm", "install", "--production", "--ignore-scripts"

    # Rebuild native addon for this platform
    cd "server" do
      system "npm", "rebuild", "better-sqlite3"
    end

    # Install everything into libexec
    libexec.install Dir["*"]
    libexec.install ".claude"

    # Create bin stub. Invoke node explicitly rather than exec'ing cli.js
    # directly — the file ships without the +x bit and relying on its
    # `#!/usr/bin/env node` shebang is brittle, so call node on it by path.
    (bin/"agent-recon").write <<~SH
      #!/bin/bash
      exec "#{Formula["node@22"].opt_bin}/node" "#{libexec}/installer/cli.js" "$@"
    SH
  end

  def post_install
    # Create data directory
    (var/"agent-recon").mkpath
  end

  def caveats
    <<~EOS
      To complete setup, run:
        agent-recon install

      The server stores data in:
        #{var}/agent-recon/

      To start the server:
        agent-recon start
        # or as a service:
        brew services start agent-recon
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agent-recon --version").strip
    assert_match "os:", shell_output("#{bin}/agent-recon detect 2>&1")
  end
end

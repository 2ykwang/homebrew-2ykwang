class ZshAside < Formula
  desc "Ask AI questions and get command suggestions at the zsh prompt"
  homepage "https://github.com/2ykwang/zsh-aside"
  head "https://github.com/2ykwang/zsh-aside.git", branch: "main"

  depends_on "jq"

  uses_from_macos "curl"
  uses_from_macos "zsh"

  def install
    pkgshare.install "zsh-aside.plugin.zsh", "lib", "prompts"
    (pkgshare/"docs").install "docs/configuration.md", "docs/context.md"
  end

  def caveats
    <<~EOS
      Add these lines to .zshrc and open a new terminal (Claude Code example).

        ASIDE_PROVIDER=claude-code
        source #{HOMEBREW_PREFIX}/share/zsh-aside/zsh-aside.plugin.zsh

      For other providers, see #{HOMEBREW_PREFIX}/share/zsh-aside/docs/configuration.md.
    EOS
  end

  test do
    assert_path_exists pkgshare/"prompts/system.md"
    assert_path_exists pkgshare/"prompts/response.schema.json"
    system "zsh", "-dfi", "-c", 'ASIDE_CONTEXT_SOURCES=() && source "$1" && aside preview test',
           "zsh", pkgshare/"zsh-aside.plugin.zsh"
  end
end

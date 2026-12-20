class ZshAside < Formula
  SHELL_ONLY_VERSION = "0.1.0"

  desc "Ask AI questions and get command suggestions at the zsh prompt"
  homepage "https://github.com/2ykwang/zsh-aside"

  stable do
    version "0.1.0"
    checksums = {
      "source" => "06e7726f4ae6548bde5e650abe8cb67458fde970db13525cad416bb7893437b3",
    }

    if version == SHELL_ONLY_VERSION
      url "https://github.com/2ykwang/zsh-aside/archive/refs/tags/v0.1.0.tar.gz"
      sha256 checksums.fetch("source")
      depends_on "jq"
    else
      cpu = on_arch_conditional(arm: "aarch64", intel: "x86_64")
      platform = on_system_conditional(macos: "apple-darwin", linux: "unknown-linux-gnu")
      target = "#{cpu}-#{platform}"
      url "https://github.com/2ykwang/zsh-aside/releases/download/v#{version}/zsh-aside-#{target}.tar.gz"
      sha256 checksums.fetch(target)
    end
  end

  head do
    url "https://github.com/2ykwang/zsh-aside.git", branch: "main"

    depends_on "rust" => :build
  end

  uses_from_macos "curl"
  uses_from_macos "zsh"

  def install
    if head?
      system "make", "build"
      (pkgshare/"bin").install "target/release/aside-core"
    elsif version == SHELL_ONLY_VERSION
      pkgshare.install "prompts"
    else
      pkgshare.install "bin"
    end

    pkgshare.install "zsh-aside.plugin.zsh", "lib"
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
    if version == SHELL_ONLY_VERSION
      assert_path_exists pkgshare/"prompts/system.md"
      assert_path_exists pkgshare/"prompts/response.schema.json"
    else
      assert_path_exists pkgshare/"bin/aside-core"
    end

    system "zsh", "-dfi", "-c", 'ASIDE_CONTEXT_SOURCES=() && source "$1" && aside preview test',
           "zsh", pkgshare/"zsh-aside.plugin.zsh"
  end
end

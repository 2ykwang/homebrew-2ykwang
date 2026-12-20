class ZshAside < Formula
  SHELL_ONLY_VERSION = "0.1.0"

  desc "Ask AI questions and get command suggestions at the zsh prompt"
  homepage "https://github.com/2ykwang/zsh-aside"

  stable do
    version "0.2.0"
    checksums = {
      "aarch64-apple-darwin" => "dde45f1bc5cdcd1d08867c64e3d2bc3f1eee1be8193d3f528d9cf7936f2ab962",
      "x86_64-apple-darwin" => "7f027691249d0ca3fc8b36ee624a3d7c49aaaf6d230b7e258dfe9264d5a5b1aa",
      "aarch64-unknown-linux-gnu" => "d5101753aedac0b9f6fc51c7faf91c6ad27100574d31cd87aefd9d96c2d0e5d5",
      "x86_64-unknown-linux-gnu" => "bb493a9e0955abdde9f58033ef911eb2d7fdc55d7c0b084334162b98a605a1b3",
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

require "json"
require "rubygems/version"

release = JSON.parse(STDIN.read)
tag = release.fetch("tag_name")
abort "Expected vMAJOR.MINOR.PATCH" unless /\Av\d+\.\d+\.\d+\z/.match?(tag)

path = File.expand_path("../rex-file-viewer.rb", __dir__)
formula = File.read(path)
version_line = /^    version "(.+)"$/
current = Gem::Version.new(formula[version_line, 1])
version = Gem::Version.new(tag.delete_prefix("v"))
abort "Refusing to downgrade from #{current} to #{version}" if version < current

assets = release.fetch("assets")
targets = %w[aarch64-apple-darwin x86_64-apple-darwin aarch64-unknown-linux-musl x86_64-unknown-linux-musl]
width = targets.map { |target| target.inspect.length }.max
checksums = targets.map do |target|
  name = "rex-file-viewer-#{target}.tar.gz"
  matches = assets.select { |asset| asset.fetch("name") == name }
  abort "Expected one #{name}" unless matches.one?

  digest = matches.first.fetch("digest")
  abort "Invalid SHA-256 for #{name}" unless /\Asha256:[0-9a-f]{64}\z/.match?(digest)

  %(      #{target.inspect.ljust(width)} => "#{digest.delete_prefix("sha256:")}",\n)
end

updated = formula.dup
updated[version_line, 1] = version.to_s
updated[/^    checksums = \{\n(.*?)^    \}$/m, 1] = checksums.join
exit if updated == formula
abort "Release #{tag} differs from the current formula" if version == current

File.write(path, updated)

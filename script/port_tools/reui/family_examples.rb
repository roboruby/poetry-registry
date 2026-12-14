# frozen_string_literal: true

# Fetches each family's docs examples (the nova style's c-<family>-N items)
# with gh into tmp/port_tools/reui/family-examples/ (the repository's file
# list is kept beside them in tree.txt), then tallies which family modules
# and which named parts the examples import, so the core's parts can be
# told from the optional ones. What is already there is kept. Run from
# the repository root:
#   ruby script/port_tools/reui/family_examples.rb FAMILY...
require "json"
require "open3"
require "fileutils"

root = File.expand_path("../../../tmp/port_tools/reui", __dir__)
abort "usage: family_examples.rb FAMILY..." if ARGV.empty?
FileUtils.mkdir_p(File.join(root, "family-examples"))
tree_file = File.join(root, "tree.txt")
unless File.exist?(tree_file)
  out, err, st = Open3.capture3("gh", "api", "repos/keenthemes/reui/git/trees/HEAD?recursive=1", "--jq", ".tree[].path")
  abort "gh failed for the file list: #{err}" unless st.success?
  File.write(tree_file, out)
end
tree = File.readlines(tree_file, chomp: true)
ARGV.each do |fam|
  names = tree.grep(%r{\Apublic/r/styles/radix-nova/c-#{fam}-\d+\.json\z}).map { |p| File.basename(p, ".json") }
  modules = Hash.new(0)
  parts = Hash.new(0)
  names.sort_by { |n| n[/\d+\z/].to_i }.each do |name|
    file = File.join(root, "family-examples/#{name}.json")
    unless File.exist?(file)
      out, err, st = Open3.capture3("gh", "api", "repos/keenthemes/reui/contents/public/r/styles/radix-nova/#{name}.json", "-H", "Accept: application/vnd.github.raw")
      abort "gh failed #{name}: #{err}" unless st.success?
      File.write(file, out)
    end
    code = JSON.parse(File.read(file))["files"].map { |f| f["content"] }.join("\n")
    code.scan(/import\s*\{([^}]*)\}\s*from\s*["']@\/components\/reui\/([^"']+)["']/m).each do |list, mod|
      modules[mod] += 1
      list.split(",").map { |s| s.strip.sub(/\Atype\s+/, "") }.reject(&:empty?).each { |p| parts["#{mod.split('/').last}:#{p}"] += 1 }
    end
  end
  puts "== #{fam}: #{names.size} examples"
  modules.sort_by { |_, v| -v }.each { |m, v| puts "  module #{m}: #{v}" }
  puts "  parts: " + parts.sort_by { |_, v| -v }.map { |p, v| "#{p.split(':').last}=#{v}" }.join(" ")
end

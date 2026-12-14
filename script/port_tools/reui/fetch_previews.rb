# frozen_string_literal: true

# Fetches each item's docs mdx (the default kind's page) and every example
# it previews (the c-<item>-N registry items, any style) from the
# library's GitHub repository with gh, into tmp/port_tools/reui/ (mdx/,
# examples/ with each example's tsx beside its json, and an order file
# per item, <item>-order.txt: index, docs heading, example, style). It
# reads ComponentPreview tags that span several lines, and keeps what is
# already there. Run from the repository root:
#   ruby script/port_tools/reui/fetch_previews.rb ITEM...
require "json"
require "open3"
require "fileutils"

def gh_raw(repo_path)
  out, err, st = Open3.capture3("gh", "api", "repos/keenthemes/reui/contents/#{repo_path}", "-H", "Accept: application/vnd.github.raw")
  return nil unless st.success?

  out
end

root = File.expand_path("../../../tmp/port_tools/reui", __dir__)
abort "usage: fetch_previews.rb ITEM..." if ARGV.empty?
FileUtils.mkdir_p([ File.join(root, "mdx"), File.join(root, "examples") ])
ARGV.each do |item|
  mdx_file = File.join(root, "mdx/#{item}.mdx")
  mdx = File.exist?(mdx_file) ? File.read(mdx_file) : gh_raw("content/docs/(components)/radix/#{item}.mdx")
  unless mdx
    puts "#{item}: no radix docs page"
    next
  end
  File.write(mdx_file, mdx)
  order = []
  heading = "Top"
  mdx.scan(/^(#+ [^\n]+)$|<ComponentPreview(.*?)\/>/m).each do |head, attrs|
    if head
      heading = head.sub(/^#+\s*/, "").strip
      next
    end
    style = attrs[/styleName="([^"]+)"/, 1]
    name = attrs[/name="([^"]+)"/, 1]
    order << [ heading, style, name ] if style && name
  end
  lines = []
  order.each_with_index do |(head, style, name), i|
    json_file = File.join(root, "examples/#{name}.json")
    json = File.exist?(json_file) ? File.read(json_file) : gh_raw("public/r/styles/#{style}/#{name}.json")
    if json
      File.write(json_file, json)
      code = JSON.parse(json)["files"].map { |f| "// #{f['path']}\n#{f['content']}" }.join("\n")
      File.write(File.join(root, "examples/#{name}.tsx"), code)
    end
    lines << "#{i}\t#{head}\t#{name}\t#{style}#{json ? '' : "\tMISSING"}"
  end
  File.write(File.join(root, "#{item}-order.txt"), lines.join("\n") + "\n")
  puts "#{item}: #{order.size} previews"
end

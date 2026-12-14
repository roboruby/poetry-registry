# frozen_string_literal: true

# Compares each of a library's ui items with the stock new-york-v4 item of
# the same name (the look Poetry's default theme re-expresses) and prints,
# per item, "same" or the lines that differ, class strings compared with
# their tokens sorted. SOURCES_DIR holds the library's item JSONs, one
# <item>.json each as its registry serves it; the stock items are fetched
# once into CACHE_DIR (tmp/port_tools/stock is a good place). Pair it with
# poetry_diff.rb, which compares against Poetry's own theme.
#   ruby script/port_tools/twin_diff.rb SOURCES_DIR CACHE_DIR [ITEM ...]
require "json"
require "net/http"
require "uri"
require "fileutils"

sources, cache = ARGV.shift(2)
abort "usage: twin_diff.rb SOURCES_DIR CACHE_DIR [ITEM ...]" unless sources && cache
FileUtils.mkdir_p(cache)

def stock(item, cache)
  file = File.join(cache, "#{item}.json")
  return JSON.parse(File.read(file)) if File.exist?(file)

  res = Net::HTTP.get_response(URI("https://ui.shadcn.com/r/styles/new-york-v4/#{item}.json"))
  return nil unless res.is_a?(Net::HTTPSuccess)

  File.write(file, res.body)
  JSON.parse(res.body)
end

# A line with its class strings' tokens sorted, so a reordering of the
# same classes reads as the same line; import lines are left out.
def normalize(line)
  line.gsub(/"([^"]*)"/) { "\"#{Regexp.last_match(1).split.sort.join(" ")}\"" }.delete_suffix(",")
end

def lines(item_json)
  (item_json["files"] || []).flat_map { |f| f["content"].to_s.lines.map(&:strip) }
                            .reject { |l| l.empty? || l.start_with?("import ") || l.start_with?("//") }
                            .map { |l| normalize(l) }
end

names = ARGV.empty? ? Dir[File.join(sources, "*.json")].map { |f| File.basename(f, ".json") } : ARGV
names.sort.each do |name|
  ours = JSON.parse(File.read(File.join(sources, "#{name}.json")))
  next unless ours["type"] == "registry:ui" && (ours["files"] || []).any? { |f| f["path"].to_s.include?("components/ui/") }

  theirs = stock(name, cache)
  unless theirs
    puts "#{name}: no stock item"
    next
  end
  a = lines(ours)
  b = lines(theirs)
  only_ours = a - b
  only_stock = b - a
  if only_ours.empty? && only_stock.empty?
    puts "#{name}: same"
  else
    puts "#{name}: differs (+#{only_ours.size} -#{only_stock.size})"
    only_ours.first(6).each { |l| puts "  + #{l[0, 160]}" }
    only_stock.first(6).each { |l| puts "  - #{l[0, 160]}" }
  end
end

# frozen_string_literal: true

# For each named ui item, lists the class tokens the original carries that
# Poetry's component does not (its Style dictionary plus the default
# theme's .cn-<component>* rules), and the reverse, after spelling the
# original's data-state variants the way Poetry's theme spells them.
# SOURCES_DIR holds the library's item JSONs (<item>.json); POETRY_UI_DIR
# is the poetry-ui gem's folder (gems/poetry-ui in a Poetry checkout). An
# ITEM may name Poetry's component folder and .cn- prefix when they differ
# from the item's name. Pair it with twin_diff.rb, which compares against
# the stock items.
#   ruby script/port_tools/poetry_diff.rb SOURCES_DIR POETRY_UI_DIR ITEM[:poetry_dir[:cn_prefix]] ...
require "json"

sources, poetry = ARGV.shift(2)
abort "usage: poetry_diff.rb SOURCES_DIR POETRY_UI_DIR ITEM[:poetry_dir[:cn_prefix]] ..." if ARGV.empty?

RENAMES = {
  "data-[state=open]" => "data-open", "data-[state=closed]" => "data-closed",
  "data-[state=active]" => "data-active", "data-[state=inactive]" => "data-inactive",
  "data-[state=checked]" => "data-checked", "data-[state=unchecked]" => "data-unchecked",
  "data-[disabled]" => "data-disabled", "data-[placeholder]" => "data-placeholder",
  "data-[orientation=horizontal]" => "data-horizontal", "data-[orientation=vertical]" => "data-vertical",
  "data-[inset]" => "data-inset", "data-[selected=true]" => "data-selected", "outline-hidden" => "outline-none"
}.freeze

def norm(token)
  t = token.dup
  RENAMES.each { |a, b| t = t.gsub(a, b) }
  t = "#{t.delete_prefix("!")}!" if t.start_with?("!") || t.include?(":!")
  t.sub(":!", ":").sub(/!\z/, "!")
end

def tokens_of(strings)
  strings.flat_map(&:split).select { |t| t.match?(/\A[!\-\[\]a-z0-9*&>:@_.(),=\/%'"#]+\z/) && t.match?(/[a-z]/) }
         .map { |t| norm(t) }.uniq
end

def original_tokens(file)
  json = JSON.parse(File.read(file))
  code = json["files"].map { |f| f["content"] }.join("\n")
  tokens_of(code.scan(/"([^"\n]*)"/).flatten.select { |s| s.include?(" ") || s.include?("-") })
end

def poetry_tokens(poetry, dir, prefix)
  style = Dir[File.join(poetry, "app/components/poetry/ui", dir, "{style,component}.rb"), File.join(poetry, "app/components/poetry/ui", dir, "*.html.erb")].map { |f| File.read(f) }.join("\n")
  css = File.read(File.join(poetry, "themes/default.css"))
  rules = css.scan(/^\.cn-#{Regexp.escape(prefix)}[\w-]*[^{]*\{([^}]*)\}/m).flatten
  applies = rules.flat_map { |r| r.scan(/@apply ([^;]*);/).flatten }
  tokens_of(style.scan(/"([^"\n]*)"/).flatten + applies)
end

ARGV.each do |spec|
  item, dir, prefix = spec.split(":")
  dir ||= item.tr("-", "_")
  prefix ||= item
  ours = original_tokens(File.join(sources, "#{item}.json"))
  theirs = poetry_tokens(poetry, dir, prefix)
  puts "=== #{item}"
  puts "  original only: #{(ours - theirs).sort.join(" ")}"
  puts "  poetry only:   #{(theirs - ours).sort.join(" ")}"
end

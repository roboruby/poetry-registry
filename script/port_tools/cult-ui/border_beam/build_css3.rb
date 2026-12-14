# frozen_string_literal: true

# The second step: builds the colour part of cult-ui-border-beam-button's
# stylesheet, compact, from border-beam 1.4.1's own output (GEN_DIR, as
# generate_141.rb writes it). Every size's gradients are written once and
# read a palette's colours from numbered triplets; a palette is one block
# of triplets (plus one for line's dark bloom): sm --P-s1..8, md
# --P-m1..9, line --P-l1..9 (stroke and inner glow), line's bloom spikes
# --P-g1..7 (per theme). Simplifications: sm and md paint the inner glow
# with the stroke's list at full alpha (the stylesheet folds the alpha
# into the layer's opacity); line's light stroke uses the dark stroke's
# geometry and colours; the bloom keeps the dark theme's alphas; mono's
# bloom is the same shape, scaled down by --P-bloom-k. Then assemble.rb.
#   ruby script/port_tools/cult-ui/border_beam/build_css3.rb GEN_DIR > colours.css
require_relative "lib_parse"

ROOT = '[data-slot="cult-ui-border-beam-button"]'
DARK = ':is([data-theme="dark"], [data-theme="auto"]:where(.dark, .dark *))'
COLORS = %w[colorful mono ocean sunset].freeze
TRIPLET = /rgba?\((\d+), (\d+), (\d+)(?:, ([\d.]+))?\)/

dir = ARGV.fetch(0)
get = ->(size, color, theme) { layers(File.read(File.join(dir, "#{size}-#{color}-#{theme}.css"))) }
triplet = ->(tok) { tok.match(TRIPLET).captures.first(3).join(", ") }
out = []
rule = ->(selector, pairs) { out << "#{selector} {\n#{pairs.map { |k, v| "  #{P}-#{k}: #{v};" }.join("\n")}\n}" unless pairs.empty? }
list = ->(gradients) { "\n    #{gradients.join(",\n    ")}" }
sel = ->(extra = "") { "#{ROOT}#{extra}" }
color_sel = ->(color) { color == "colorful" ? "" : "[data-color=\"#{color}\"]" }

# Replaces the n-th colour token of each gradient with a slot.
slotted = lambda do |gradients, prefix, alpha: false|
  gradients.each_with_index.map do |g, i|
    g.gsub(TRIPLET) { alpha && $4 && $4.to_f != 1 ? "rgba(var(#{P}-#{prefix}#{i + 1}), #{$4})" : "rgb(var(#{P}-#{prefix}#{i + 1}))" }
  end
end

# Sheen and glint, per theme.
dark = get.("sm", "colorful", "dark")
light = get.("sm", "colorful", "light")
rule.(sel.(), "sheen" => light[:stroke][0], "glint" => light[:bloom][0])
rule.(sel.(DARK), "sheen" => dark[:stroke][0], "glint" => dark[:bloom][0])

# sm and md: one list each, slots s and m.
{ "sm" => "s", "md" => "m" }.each do |size, prefix|
  rule.(sel.("[data-beam-size=\"#{size}\"]"), "colors" => list.(slotted.(get.(size, "colorful", "dark")[:stroke][1..], prefix)))
end

# line: the dark stroke's list (its highlight a variable), the inner glow,
# the bloom's spikes (slots g) and its pool (a variable).
ld = get.("line", "colorful", "dark")
ll = get.("line", "colorful", "light")
stroke = [ ld[:stroke][0].sub(/, rgba.*\z/) { ", var(#{P}-highlight))" } ] + slotted.(ld[:stroke][1..], "l")
inner = ld[:inner].each_with_index.map { |g, i| g.sub(TRIPLET) { "rgba(var(#{P}-l#{i + 1}), #{$4})" } }
spikes = ld[:bloom].first(7).each_with_index.map do |g, i|
  g.gsub(TRIPLET) { $4 && $4.to_f != 1 ? "rgba(var(#{P}-g#{i + 1}), #{$4})" : "rgb(var(#{P}-g#{i + 1}))" }
end
rule.(sel.("[data-beam-size=\"line\"]"),
      "stroke" => list.(stroke), "inner" => list.(inner), "bloom" => list.(spikes + [ "var(#{P}-pool)" ]),
      "highlight" => ll[:stroke][0][/, (rgba.*)\)\z/, 1], "pool" => ll[:bloom][7])
rule.(sel.("[data-beam-size=\"line\"]#{DARK}"),
      "highlight" => ld[:stroke][0][/, (rgba.*)\)\z/, 1], "pool" => ld[:bloom][7..].join(", "))

# The palettes: sm, md and line slots, then line's bloom per theme.
COLORS.each do |color|
  values = {}
  get.("sm", color, "dark")[:stroke][1..].each_with_index { |g, i| values["s#{i + 1}"] = triplet.(g) }
  get.("md", color, "dark")[:stroke][1..].each_with_index { |g, i| values["m#{i + 1}"] = triplet.(g) }
  get.("line", color, "dark")[:stroke][1..].each_with_index { |g, i| values["l#{i + 1}"] = triplet.(g) }
  get.("line", color, "light")[:bloom].first(7).each_with_index { |g, i| values["g#{i + 1}"] = triplet.(g) }
  rule.(sel.(color_sel.(color)), values)
  dark_bloom = get.("line", color, "dark")[:bloom].first(7).each_with_index.to_h { |g, i| [ "g#{i + 1}", triplet.(g) ] }
  rule.(sel.("#{color_sel.(color)}#{DARK}"), dark_bloom)
end

# Mono's bloom is far fainter than the colour palettes': the ratio of its
# first spike's alpha to colorful's, per theme.
alpha = ->(color, theme) { (get.("line", color, theme)[:bloom][0][TRIPLET, 4] || "1").to_f }
rule.(sel.("[data-beam-size=\"line\"][data-color=\"mono\"]"), "bloom-k" => (alpha.("mono", "light") / alpha.("colorful", "light")).round(2))
rule.(sel.("[data-beam-size=\"line\"][data-color=\"mono\"]#{DARK}"), "bloom-k" => (alpha.("mono", "dark") / alpha.("colorful", "dark")).round(2))

text = out.join("\n")
puts text
warn "bytes: #{text.bytesize}"

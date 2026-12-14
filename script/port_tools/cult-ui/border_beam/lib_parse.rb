# frozen_string_literal: true

# Reads the layers (stroke, inner glow, bloom) out of one stylesheet that
# border-beam's generator wrote (generate_141.rb), each as its list of
# gradients with the instance's custom properties renamed. Loaded by
# build_css3.rb; it runs nothing itself.
P = "--beam-btn"
COLOR = /rgba?\([^()]*\)/
def rule_body(css, head)
  at = css.index(head) or raise "no rule #{head}"
  open = css.index("{", at)
  depth = 0
  (open...css.size).each do |i|
    depth += 1 if css[i] == "{"
    depth -= 1 if css[i] == "}"
    return css[(open + 1)...i] if depth.zero?
  end
end

def declaration(body, name)
  m = body.match(/(?:^|\n)\s*#{Regexp.escape(name)}:\s*(.*?);\s*(?=\n\s*[-a-z]+:|\n?\z)/m) or return nil
  m[1]
end

def normal(text)
  text.gsub(/\s*\*\s*var\(--beam-spike-mul, 1\)/, "")
      .gsub(/var\(--beam-([a-z0-9]+)-ID\)/) { "var(#{P}-#{$1})" }
      .gsub(/\s+/, " ").gsub("( ", "(").gsub(" )", ")").gsub("radial-gradient(ellipse ", "radial-gradient(").gsub("calc(100%)", "100%").strip
end

def split_top(list)
  parts = []
  depth = 0
  current = +""
  list.each_char do |ch|
    depth += 1 if ch == "("
    depth -= 1 if ch == ")"
    if ch == "," && depth.zero?
      parts << current.strip
      current = +""
    else
      current << ch
    end
  end
  parts << current.strip
end

def layers(css)
  after = rule_body(css, '[data-beam="ID"][data-active]::after')
  before = rule_body(css, '[data-beam="ID"][data-active]::before')
  bloom = rule_body(css, '[data-beam="ID"] [data-beam-bloom] {')
  {
    stroke: split_top(normal(declaration(after, "background"))),
    inner: split_top(normal(declaration(before, "background"))),
    bloom: split_top(normal(declaration(bloom, "background")))
  }
end

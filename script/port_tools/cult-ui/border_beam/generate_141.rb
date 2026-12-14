# frozen_string_literal: true

# The first step of rebuilding cult-ui-border-beam-button's stylesheet:
# runs border-beam 1.4.1's own CSS generator (the npm package's
# dist/index.es.js) in headless Chrome for every size, colour, theme and
# static setting the port carries, and writes each result to
# OUT_DIR/<size>-<color>-<theme>[-static].css with the instance id "ID".
# The dist's framework imports are stubbed: only the generator runs, and
# the stub names the 1.4.1 build's minified exports, so another version
# needs them read again. Then build_css3.rb and assemble.rb.
#   bundle exec ruby script/port_tools/cult-ui/border_beam/generate_141.rb DIST_FILE OUT_DIR
require "ferrum"
require "json"
require "fileutils"

dist = File.read(ARGV.fetch(0))
out = ARGV.fetch(1)
FileUtils.mkdir_p(out)

stub = <<~JS
  const ve = () => null, Ie = null, We = () => null;
  const Le = (f) => f, Be = () => "", Pe = () => ({}), E = (v) => [v, () => {}], A = () => {}, He = (f) => f, Xe = (f) => f();
JS
body = dist.lines.reject { _1.start_with?("import ") }.join
source = "#{stub}#{body}\nexport { no as generate, pe as themes, Ee as presets };\n"

combos = []
%w[sm md line].each do |size|
  %w[colorful mono ocean sunset].each do |color|
    %w[dark light].each do |theme|
      [ false, true ].each do |static|
        next if color == "mono" && static # mono is always static

        combos << { size: size, color: color, theme: theme, static: static }
      end
    end
  end
end

browser = Ferrum::Browser.new(headless: true, timeout: 60, browser_options: { "no-sandbox" => nil })
page = browser.create_page
page.go_to("about:blank")
page.evaluate("window.__src = #{source.to_json}; 0")
results = page.evaluate_async(<<~JS, 30, combos)
  const combos = arguments[0];
  const done = arguments[arguments.length - 1];
  const url = URL.createObjectURL(new Blob([window.__src], { type: "text/javascript" }));
  import(url).then((mod) => {
    done(combos.map((c) => {
      const F = mod.themes[c.size][c.theme];
      const preset = mod.presets[c.size];
      const css = mod.generate({
        id: "ID", borderRadius: 10, borderWidth: preset.borderWidth,
        duration: c.size === "line" ? 3.1 : 1.96,
        strokeOpacity: F.strokeOpacity, innerOpacity: F.innerOpacity, bloomOpacity: F.bloomOpacity,
        innerShadow: F.innerShadow, size: c.size, colorVariant: c.color,
        staticColors: c.color === "mono" ? true : c.static,
        brightness: F.brightness ?? 1.3, saturation: F.saturation,
        hueRange: c.size === "line" ? 13 : 30, theme: c.theme,
        hairlineOpacity: F.hairlineOpacity, glowSize: 1
      });
      return { ...c, css };
    }));
  }).catch((e) => done({ error: String(e) }));
JS
abort results.inspect if results.is_a?(Hash)

results.each do |r|
  name = [ r["size"], r["color"], r["theme"], (r["static"] ? "static" : nil) ].compact.join("-")
  File.write(File.join(out, "#{name}.css"), r["css"])
end
puts "#{results.size} written to #{out}"
browser.quit

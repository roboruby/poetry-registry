# frozen_string_literal: true

# Screenshots a preview of one of the original's docs pages with the site's
# theme chosen (it reads localStorage "liquid-glass-theme", else the emulated
# prefers-color-scheme; a headless browser gets dark), after the glass has
# drawn, and prints the preview's page colour and the canvases it holds.
# SELECTOR@N picks the Nth match holding a canvas (the docs previews are
# .bg-stage, in page order); hover:, press: and click: steps run first.
# NOWEBGL=1 shoots the look without WebGL. Run from the repository root (its
# bundle has the browser driver):
#
#   bundle exec ruby script/port_tools/liquid-glass/shoot_lg.rb URL OUT.png WIDTH light|dark ['.bg-stage@N'] [hover:CSS] [press:CSS] [click:CSS]
require "ferrum"
require "json"

url, out, width, scheme, *steps = ARGV
abort "usage: shoot_lg.rb URL OUT.png WIDTH light|dark [SELECTOR@N] [hover:CSS] [press:CSS] [click:CSS]" unless url && out
width = (width || 1280).to_i
scheme ||= "light"
pick = steps.find { !_1.include?(":") || _1.include?("@") }
browser = Ferrum::Browser.new(window_size: [ width, 1000 ], timeout: 40, process_timeout: 40,
                              browser_options: ENV["NOWEBGL"] ? { "disable-webgl" => nil, "disable-3d-apis" => nil } : { "enable-unsafe-swiftshader" => nil, "use-angle" => "swiftshader" })
begin
  page = browser.create_page
  page.resize(width: width, height: 1000)
  page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: scheme } ])
  page.go_to(url)
  page.evaluate("localStorage.setItem('liquid-glass-theme', #{scheme.to_json})")
  page.go_to(url)
  sleep 4
  sel, nth = (pick || "main .not-prose, main [class*=preview], main div").split("@")
  box = page.evaluate(<<~JS)
    (() => {
      for (const bar of document.querySelectorAll("body *")) {
        const pos = getComputedStyle(bar).position;
        if (pos === "fixed" || pos === "sticky") bar.style.visibility = "hidden";
      }
      const all = [...document.querySelectorAll(#{sel.to_json})].filter(e => { const r = e.getBoundingClientRect(); return r.width > 240 && r.height > 120 && e.querySelector("canvas") });
      const el = all[#{(nth || 0).to_i}] || all[0];
      if (!el) return null;
      el.scrollIntoView({block: "center"});
      const r = el.getBoundingClientRect();
      const bg = getComputedStyle(el).backgroundColor;
      const canvases = [...el.querySelectorAll("canvas")].map(c => { const b = c.getBoundingClientRect(); return `${c.width}x${c.height}@${Math.round(b.left - r.left)},${Math.round(b.top - r.top)} ${Math.round(b.width)}x${Math.round(b.height)}` });
      return {x: r.left + scrollX, y: r.top + scrollY, w: r.width, h: Math.min(r.height, 1600), bg, theme: document.documentElement.dataset.theme, body: getComputedStyle(document.body).backgroundColor, canvases};
    })()
  JS
  abort "no preview with a canvas found" unless box
  steps.each do |step|
    kind, css = step.split(":", 2)
    next unless css && %w[hover press click].include?(kind)
    node = page.at_css(css)
    abort "no #{css}" unless node
    x, y = node.find_position
    page.mouse.move(x: x, y: y)
    page.mouse.down if kind == "press"
    page.mouse.click(x: x, y: y) if kind == "click"
    sleep 1.2
  end
  page.screenshot(path: out, area: { x: box["x"], y: box["y"], width: box["w"], height: box["h"] })
  puts "#{out}: #{box["w"].round}x#{box["h"].round} theme=#{box["theme"]} panel=#{box["bg"]} body=#{box["body"]} canvases=#{box["canvases"].join(" | ")}"
ensure
  browser.quit
end

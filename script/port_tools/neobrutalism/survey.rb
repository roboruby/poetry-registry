# frozen_string_literal: true

# Shoots every visible docs preview panel of a neobrutalism.dev docs page,
# with the site's fixed and sticky bars hidden, into OUT_DIR as
# ITEM-original-N-WIDTH.png, and at a width of 1000 or more prints the
# computed look of each distinct data-slot inside each panel (fill, colour,
# border, outline, radius, shadow, type, padding and gap). OUT_DIR defaults
# to tmp/port_tools/neobrutalism/shots. Run from the repository root:
#   bundle exec ruby script/port_tools/neobrutalism/survey.rb ITEM WIDTH [OUT_DIR]
require "ferrum"
require "json"
require "fileutils"

item, width, out_dir = ARGV
abort "usage: survey.rb ITEM WIDTH [OUT_DIR]" unless item
width = (width || 1280).to_i
out_dir ||= File.expand_path("../../../tmp/port_tools/neobrutalism/shots", __dir__)
FileUtils.mkdir_p(out_dir)
url = "https://www.neobrutalism.dev/docs/#{item}"

HIDE = <<~JS
  (() => {
    for (const el of document.querySelectorAll("body *")) {
      const pos = getComputedStyle(el).position;
      if ((pos === "fixed" || pos === "sticky") && !el.closest('[role="tabpanel"]')) el.style.setProperty("display", "none", "important");
    }
    const banner = document.querySelector("[data-hire-me-banner]");
    if (banner) banner.style.setProperty("display", "none", "important");
  })()
JS

DUMP = <<~JS
  ((n) => {
    const panel = document.querySelectorAll('[role="tabpanel"]')[n];
    const seen = {};
    const pick = (e) => { const s = getComputedStyle(e); const r = e.getBoundingClientRect();
      return {tag: e.tagName.toLowerCase(), box: [Math.round(r.width * 10) / 10, Math.round(r.height * 10) / 10], bg: s.backgroundColor, color: s.color,
              border: s.borderTopWidth + " " + s.borderTopStyle + " " + s.borderTopColor, outline: s.outlineWidth + " " + s.outlineStyle + " " + s.outlineColor,
              radius: s.borderRadius, shadow: s.boxShadow, font: s.fontSize + "/" + s.lineHeight + " " + s.fontWeight, padding: s.padding, gap: s.gap};
    };
    for (const e of panel.querySelectorAll("[data-slot]")) {
      const k = e.getAttribute("data-slot") + (e.dataset.variant ? ":" + e.dataset.variant : "") + (e.dataset.size ? ":" + e.dataset.size : "");
      if (!seen[k]) seen[k] = pick(e);
    }
    return seen;
  })
JS

browser = Ferrum::Browser.new(window_size: [ width, 1000 ], timeout: 60, process_timeout: 60)
begin
  page = browser.create_page
  page.go_to(url)
  sleep 3
  page.evaluate(HIDE)
  count = page.evaluate(%(document.querySelectorAll('[role="tabpanel"]').length))
  count.times do |n|
    box = page.evaluate(<<~JS)
      (() => { const e = document.querySelectorAll('[role="tabpanel"]')[#{n}]; e.scrollIntoView({block: "start"}); const r = e.getBoundingClientRect();
        return {x: r.left + scrollX, y: r.top + scrollY, w: r.width, h: Math.min(r.height, 2400)}; })()
    JS
    next if box["w"] < 2 || box["h"] < 2

    sleep 0.4
    page.set_viewport(width: width, height: [ (box["y"] + box["h"]).ceil + 10, 1000 ].max) if box["y"] + box["h"] > 1000
    file = File.join(out_dir, "#{item}-original-#{n}-#{width}.png")
    page.screenshot(path: file, area: { x: box["x"], y: box["y"], width: box["w"], height: box["h"] })
    puts "## panel #{n}: #{File.basename(file)} #{box["w"].round}x#{box["h"].round}"
    page.evaluate("(#{DUMP})(#{n})").each { |k, v| puts "  #{k}: #{JSON.generate(v)}" } if width >= 1000
  end
ensure
  browser.quit
end

# frozen_string_literal: true

# Screenshots one of the library's docs pages with the reader's colour
# scheme emulated (light or dark; the site wears its own theme and
# defaults to dark in a headless browser), cropped to the first preview
# box below the tabs when one is found, with fixed and sticky bars
# hidden. Run it with the repository's bundle:
#   bundle exec ruby script/port_tools/astryx/shoot_scheme.rb URL OUT.png WIDTH light|dark
require "ferrum"

url, out, width, scheme = ARGV
abort "usage: shoot_scheme.rb URL OUT.png WIDTH light|dark" unless url && out
width = (width || 1280).to_i
browser = Ferrum::Browser.new(window_size: [ width, 1000 ], timeout: 40, process_timeout: 40)
begin
  page = browser.create_page
  page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: scheme || "light" } ])
  page.go_to(url)
  sleep 3
  box = page.evaluate(<<~JS)
    (() => {
      const tabs = document.querySelector('[role="tablist"]');
      const top = tabs ? tabs.getBoundingClientRect().bottom : 0;
      const boxes = [...document.querySelectorAll("main div, div")].filter(e => {
        const r = e.getBoundingClientRect();
        const cs = getComputedStyle(e);
        return r.top >= top && r.width > 300 && r.height > 150 && parseFloat(cs.borderTopLeftRadius) >= 8 && cs.backgroundColor !== "rgba(0, 0, 0, 0)";
      });
      const el = boxes[0];
      if (!el) return null;
      for (const bar of document.querySelectorAll("body *")) {
        const pos = getComputedStyle(bar).position;
        if (pos === "fixed" || pos === "sticky") bar.style.visibility = "hidden";
      }
      el.scrollIntoView({block: "start"});
      const r = el.getBoundingClientRect();
      return {x: r.left + scrollX, y: r.top + scrollY, w: r.width, h: Math.min(r.height, 1600)};
    })()
  JS
  sleep 1
  if box
    page.screenshot(path: out, area: { x: box["x"], y: box["y"], width: box["w"], height: box["h"] })
    puts "#{out}: preview box #{box["w"].round}x#{box["h"].round}"
  else
    page.screenshot(path: out)
    puts "#{out}: no box found, the first window"
  end
ensure
  browser.quit
end

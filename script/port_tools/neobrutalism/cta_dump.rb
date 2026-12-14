# frozen_string_literal: true

# Dumps the CTA section's star waves on neobrutalism.dev's SaaS template
# page (every <use>: href, x, y, width, height, transform and colour), its
# symbols and the boxes of its main parts, as JSON, so a port's generated
# rows can be diffed against the running original row by row. OUT.json
# defaults to tmp/port_tools/neobrutalism/shots/saas-cta-waves-WIDTH.json.
# Run from the repository root:
#   bundle exec ruby script/port_tools/neobrutalism/cta_dump.rb [WIDTH] [OUT.json]
require "ferrum"
require "json"
require "fileutils"

width = (ARGV[0] || 1280).to_i
out = ARGV[1] || File.expand_path("../../../tmp/port_tools/neobrutalism/shots/saas-cta-waves-#{width}.json", __dir__)
FileUtils.mkdir_p(File.dirname(out))
browser = Ferrum::Browser.new(window_size: [ width, 1000 ], timeout: 60, process_timeout: 60)
begin
  page = browser.create_page
  page.go_to("https://www.neobrutalism.dev/templates/saas")
  sleep 3
  data = page.evaluate(<<~JS)
    (() => {
      const section = document.querySelectorAll("section")[9];
      const uses = [...section.querySelectorAll("use")].map((u) => ({
        href: u.getAttribute("href"), x: u.getAttribute("x"), y: u.getAttribute("y"),
        width: u.getAttribute("width"), height: u.getAttribute("height"),
        transform: u.getAttribute("transform"), color: u.style.color }));
      const box = (e) => { if (!e) return null; const r = e.getBoundingClientRect(); return [Math.round(r.width), Math.round(r.height)]; };
      return { width: innerWidth, section: box(section), uses_count: uses.length,
               symbols: [...section.querySelectorAll("symbol")].map((s) => s.id),
               inner: box(section.firstElementChild), star_box: box(section.firstElementChild.firstElementChild),
               uses };
    })()
  JS
  File.write(out, JSON.pretty_generate(data))
  puts "#{out}: #{data["uses_count"]} uses, section #{data["section"].inspect}, star box #{data["star_box"].inspect}, symbols #{data["symbols"].inspect}"
ensure
  browser.quit
end

# frozen_string_literal: true

# Lists the top-level parts of neobrutalism.dev's SaaS template page, one
# per line (tag | id | class head | top | width | height), so each section
# can be shot by selector with shoot.rb. Run from the repository root:
#   bundle exec ruby script/port_tools/neobrutalism/saas_ids.rb [WIDTH]
require "ferrum"
require "json"

width = (ARGV[0] || 1280).to_i
browser = Ferrum::Browser.new(window_size: [ width, 1000 ], timeout: 60, process_timeout: 60)
begin
  page = browser.create_page
  page.go_to("https://www.neobrutalism.dev/templates/saas")
  sleep 3
  rows = page.evaluate(<<~JS)
    [...document.querySelectorAll("header, section, footer, main > *, form, [role=status]")].map((e) => {
      const r = e.getBoundingClientRect();
      return [e.tagName.toLowerCase(), e.id, (e.className.baseVal ?? e.className).toString().slice(0, 90), Math.round(r.top + scrollY), Math.round(r.width), Math.round(r.height)];
    })
  JS
  rows.each { |r| puts r.join(" | ") }
ensure
  browser.quit
end

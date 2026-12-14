# frozen_string_literal: true

# Shoots every docs preview of an item on the library's site in one
# browser, cropped to the rendered example (the preview's first child,
# without the code under it). Run from the repository root:
#   bundle exec ruby script/port_tools/reui/shoot_all.rb ITEM OUT_PREFIX WIDTH light|dark [html]
# ITEM is the slug of the default docs page (badge) or KIND/slug
# (base/stepper: the default stepper page crashes when its fifth example
# mounts). Writes OUT_PREFIX-N.png for each preview N in page order;
# "html" also writes OUT_PREFIX-N.html. Fixed and sticky layers (the
# header, a sign-up dialog and its blurred backdrop) are hidden again
# before every picture.
require "ferrum"
require "json"

item, prefix, width, scheme, html = ARGV
width = (width || 1280).to_i
scheme = scheme == "dark" ? "dark" : "light"
url = item.include?("/") ? "https://reui.io/docs/components/#{item}" : "https://reui.io/docs/components/radix/#{item}"
browser = Ferrum::Browser.new(window_size: [ 1280, 1000 ], timeout: 60, process_timeout: 60)
PICK = "document.querySelectorAll('[data-slot=\"preview\"]')"
HIDE = <<~JS
  void (() => { for (const el of document.querySelectorAll("body *")) { const pos = getComputedStyle(el).position;
    if ((pos === "fixed" || pos === "sticky") && !el.closest('[data-slot="preview"]')) el.style.setProperty("display", "none", "important"); }
    document.body.style.setProperty("overflow", "visible", "important"); document.body.style.removeProperty("pointer-events"); })()
JS
begin
  page = browser.create_page
  page.resize(width: width, height: 1000)
  page.go_to(url)
  page.evaluate("localStorage.setItem('theme', #{scheme.to_json})")
  page.refresh
  sleep 4
  count = page.evaluate("#{PICK}.length")
  shot = 0
  count.times do |n|
    page.evaluate("void (() => { const e = #{PICK}[#{n}]; if (e) e.scrollIntoView({block: 'center'}); })()")
    sleep 1.2
    page.evaluate(HIDE)
    sleep 0.2
    box = page.evaluate(<<~JS)
      (() => { const p = #{PICK}[#{n}]; const e = p && p.firstElementChild; if (!e) return null; const r = e.getBoundingClientRect();
        return {x: r.left + scrollX, y: r.top + scrollY, w: r.width, h: r.height, html: e.outerHTML}; })()
    JS
    unless box
      warn "preview #{n}: gone"
      next
    end
    page.screenshot(path: "#{prefix}-#{n}.png", area: { x: box["x"], y: box["y"], width: box["w"], height: box["h"] })
    File.write("#{prefix}-#{n}.html", box["html"]) if html
    shot += 1
  end
  puts "#{shot} of #{count} previews at window #{page.evaluate("innerWidth")}, dark #{page.evaluate("document.documentElement.classList.contains('dark')")}"
ensure
  browser.quit
end

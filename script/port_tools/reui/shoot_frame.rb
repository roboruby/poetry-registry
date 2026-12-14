# frozen_string_literal: true

# Screenshots one docs example on its own preview route (the page the
# docs iframe loads), at a true window width, in light or dark, full
# page, and can drive it first. Run from the repository root:
#   bundle exec ruby script/port_tools/reui/shoot_frame.rb EXAMPLE OUT.png WIDTH light|dark [step ...]
# EXAMPLE is the example's registry name (c-data-grid-1); the order and
# the docs headings of an item's examples are in
# tmp/port_tools/reui/<item>-order.txt (fetch_previews.rb). Steps run in
# order before the picture:
#   click:CSS  hover:CSS  focus:CSS  press:KEY  type:TEXT  tab  wait:SECONDS
#   html (print the body's HTML, trimmed)  dump:CSS (computed style of matches)
#   height:PX (window height, default 900; the picture is the full page)
require "ferrum"
require "json"

example, out, width, scheme, *steps = ARGV
abort "usage: shoot_frame.rb EXAMPLE OUT.png WIDTH light|dark [step ...]" unless example && out
width = (width || 1280).to_i
scheme = scheme == "dark" ? "dark" : "light"
height = (steps.find { _1.start_with?("height:") }&.split(":", 2)&.last || 900).to_i
url = "https://reui.io/preview/radix/example/#{example}?base=base&style=nova&font=inter&fontHeading=inherit&iconLibrary=lucide"
browser = Ferrum::Browser.new(window_size: [ width, height ], timeout: 60, process_timeout: 60)
begin
  page = browser.create_page
  page.resize(width: width, height: height)
  page.go_to(url)
  page.evaluate("localStorage.setItem('theme', #{scheme.to_json})")
  page.refresh
  sleep 3
  steps.each do |step|
    verb, arg = step.split(":", 2)
    case verb
    when "click", "hover"
      pt = page.evaluate("(() => { const e = document.querySelector(#{arg.to_json}); e.scrollIntoView({block: 'center'}); const r = e.getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2]; })()")
      page.mouse.move(x: pt[0], y: pt[1])
      page.mouse.click(x: pt[0], y: pt[1]) if verb == "click"
      sleep 0.4
    when "focus" then page.evaluate("void document.querySelector(#{arg.to_json}).focus()")
    when "press" then page.keyboard.type(arg.to_sym)
    when "type" then page.keyboard.type(arg)
    when "tab" then page.keyboard.type(:tab)
    when "wait" then sleep arg.to_f
    when "html" then puts page.evaluate("document.body.outerHTML").gsub(/\s+/, " ")[0, 40_000]
    when "dump"
      puts JSON.pretty_generate(page.evaluate(<<~JS))
        [...document.querySelectorAll(#{arg.to_json})].slice(0, 30).map(e => { const s = getComputedStyle(e); const r = e.getBoundingClientRect();
          return {tag: e.tagName, slot: e.dataset.slot, state: e.dataset.state, text: (e.innerText || "").slice(0, 30), cls: (e.getAttribute("class") || "").slice(0, 200),
                  box: [Math.round(r.width * 10) / 10, Math.round(r.height * 10) / 10], bg: s.backgroundColor, color: s.color,
                  border: s.borderTopWidth + " " + s.borderTopStyle + " " + s.borderTopColor, radius: s.borderRadius, shadow: s.boxShadow,
                  font: s.fontSize + "/" + s.lineHeight + " " + s.fontWeight, padding: s.padding, gap: s.gap}; })
      JS
    end
  end
  sleep 0.5
  page.screenshot(path: out, full: true)
  puts "#{out}: window #{page.evaluate('innerWidth')}, dark #{page.evaluate("document.documentElement.classList.contains('dark')")}"
ensure
  browser.quit
end

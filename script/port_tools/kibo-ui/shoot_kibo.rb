# frozen_string_literal: true

# Screenshots a preview of one of the original's docs pages at a true
# window width, in the site's light or dark theme (set in
# localStorage.theme), with the sticky bars hidden, and can drive it first.
# ITEM is the docs slug (rating, code-block, announcement). N is the
# preview's index on the page (0 is the hero preview; default 0); "list"
# prints every preview's size and text and exits. Steps run in order before
# the picture: click:CSS, hover:CSS, focus:CSS, press:KEY, tab,
# wait:SECONDS, dump:CSS (prints the computed style of every match inside
# the preview) and html (prints the preview's outer HTML, trimmed). Run from
# the repository root (its bundle has the browser driver):
#
#   bundle exec ruby script/port_tools/kibo-ui/shoot_kibo.rb ITEM OUT.png WIDTH light|dark [N|list] [step ...]
require "ferrum"
require "json"

item, out, width, scheme, nth, *steps = ARGV
abort "usage: shoot_kibo.rb ITEM OUT.png WIDTH light|dark [N|list] [step ...]" unless item && out
width = (width || 1280).to_i
scheme = scheme == "dark" ? "dark" : "light"
url = "https://www.kibo-ui.com/components/#{item}"
PANEL = '[role="tabpanel"][id$="-content-preview"]'

browser = Ferrum::Browser.new(window_size: [ 1280, 1000 ], timeout: 60, process_timeout: 60)
begin
  page = browser.create_page
  page.resize(width: width, height: 1000)
  page.go_to(url)
  page.evaluate("localStorage.setItem('theme', #{scheme.to_json})")
  page.refresh
  sleep 3
  page.evaluate(<<~JS)
    (() => {
      for (const el of document.querySelectorAll("body *")) {
        const pos = getComputedStyle(el).position;
        if ((pos === "fixed" || pos === "sticky") && !el.closest(#{PANEL.to_json})) el.style.setProperty("display", "none", "important");
      }
    })()
  JS
  if nth == "list"
    puts JSON.pretty_generate(page.evaluate(<<~JS))
      [...document.querySelectorAll(#{PANEL.to_json})].map((e, i) => { const r = e.getBoundingClientRect();
        return {i, w: Math.round(r.width), h: Math.round(r.height), text: e.innerText.slice(0, 160)}; })
    JS
    puts "innerWidth #{page.evaluate("innerWidth")}, dark #{page.evaluate("document.documentElement.classList.contains('dark')")}"
    exit
  end
  nth = nth.to_i
  find = "[...document.querySelectorAll(#{PANEL.to_json})][#{nth}]"
  page.evaluate("void #{find}?.scrollIntoView({block: 'start'})")
  sleep 0.5
  steps.each do |step|
    verb, arg = step.split(":", 2)
    case verb
    when "click"
      pt = page.evaluate("(() => { const r = #{find}.querySelectorAll(#{arg.to_json})[0].getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2]; })()")
      page.mouse.move(x: pt[0], y: pt[1])
      page.mouse.click(x: pt[0], y: pt[1])
    when "hover"
      pt = page.evaluate("(() => { const r = #{find}.querySelectorAll(#{arg.to_json})[0].getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2]; })()")
      page.mouse.move(x: pt[0], y: pt[1])
    when "focus" then page.evaluate("#{find}.querySelector(#{arg.to_json}).focus()")
    when "press" then page.keyboard.type(arg.to_sym)
    when "tab" then page.keyboard.type(:tab)
    when "wait" then sleep arg.to_f
    when "html" then puts page.evaluate("#{find}.outerHTML").gsub(/\s+/, " ")[0, 20_000]
    when "dump"
      puts JSON.pretty_generate(page.evaluate(<<~JS))
        [...#{find}.querySelectorAll(#{arg.to_json})].slice(0, 12).map(e => { const s = getComputedStyle(e); const r = e.getBoundingClientRect();
          return {tag: e.tagName, cls: (e.getAttribute("class") || "").slice(0, 120), box: [Math.round(r.width), Math.round(r.height)], bg: s.backgroundColor, color: s.color, fill: s.fill,
                  border: s.border, radius: s.borderRadius, shadow: s.boxShadow, font: s.font, padding: s.padding, gap: s.gap, outline: s.outline, transition: s.transition}; })
      JS
    end
  end
  sleep 0.6
  box = page.evaluate(<<~JS)
    (() => { const e = #{find}; if (!e) return null; const r = e.getBoundingClientRect();
      return {x: r.left + scrollX, y: r.top + scrollY, w: r.width, h: Math.min(r.height, 3000)}; })()
  JS
  abort "no preview #{nth}" unless box
  page.screenshot(path: out, area: { x: box["x"], y: box["y"], width: box["w"], height: box["h"] })
  puts "#{out}: #{box["w"].round}x#{box["h"].round} at window #{page.evaluate("innerWidth")}"
ensure
  browser.quit
end

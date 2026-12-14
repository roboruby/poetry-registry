# frozen_string_literal: true

# Screenshots one docs preview of the library's site at a true window
# width, in the site's light or dark theme, cropped to the rendered
# example (without the code under it), and can drive it first. Run from
# the repository root:
#   bundle exec ruby script/port_tools/reui/shoot_reui.rb ITEM OUT.png WIDTH light|dark [N|list] [step ...]
# ITEM is the slug of the default docs page (badge, rating), KIND/slug for
# another kind's page (base/stepper: the default stepper page crashes when
# its fifth example mounts) or a full URL. N is the preview's index on the
# page (0 is the top preview; default 0); "list" prints every preview's
# index, heading, size and text and exits. Steps run in order before the
# picture:
#   click:CSS  hover:CSS  focus:CSS  press:KEY  tab  wait:SECONDS
#   dump:CSS (computed style of every match inside the preview)
#   html (the example's outer HTML, trimmed)
# CSS in a step is matched inside the preview, first match. Fixed and
# sticky layers (the header, a sign-up dialog and its blurred backdrop)
# are hidden.
require "ferrum"
require "json"

item, out, width, scheme, nth, *steps = ARGV
abort "usage: shoot_reui.rb ITEM OUT.png WIDTH light|dark [N|list] [step ...]" unless item && out
width = (width || 1280).to_i
scheme = scheme == "dark" ? "dark" : "light"
url = if item.start_with?("http") then item
elsif item.include?("/") then "https://reui.io/docs/components/#{item}"
else "https://reui.io/docs/components/radix/#{item}"
end
PANEL = '[data-slot="preview"]'
HIDE = <<~JS
  void (() => { for (const el of document.querySelectorAll("body *")) { const pos = getComputedStyle(el).position;
    if ((pos === "fixed" || pos === "sticky") && !el.closest('[data-slot="preview"]')) el.style.setProperty("display", "none", "important"); }
    document.body.style.setProperty("overflow", "visible", "important"); })()
JS

browser = Ferrum::Browser.new(window_size: [ 1280, 1000 ], timeout: 60, process_timeout: 60)
begin
  page = browser.create_page
  page.resize(width: width, height: 1000)
  page.go_to(url)
  page.evaluate("localStorage.setItem('theme', #{scheme.to_json})")
  page.refresh
  sleep 4
  page.evaluate(HIDE)
  if nth == "list"
    puts JSON.pretty_generate(page.evaluate(<<~JS))
      [...document.querySelectorAll(#{PANEL.to_json})].map((e, i) => { const r = e.getBoundingClientRect();
        return {i, w: Math.round(r.width), h: Math.round(r.height), text: e.innerText.replace(/\\s+/g, " ").slice(0, 160)}; })
    JS
    puts "innerWidth #{page.evaluate("innerWidth")}, dark #{page.evaluate("document.documentElement.classList.contains('dark')")}"
    exit
  end
  nth = nth.to_i
  find = "document.querySelectorAll(#{PANEL.to_json})[#{nth}].firstElementChild"
  page.evaluate("void #{find}.scrollIntoView({block: 'center'})")
  sleep 1
  steps.each do |step|
    verb, arg = step.split(":", 2)
    case verb
    when "click", "hover"
      pt = page.evaluate("(() => { const r = #{find}.querySelector(#{arg.to_json}).getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2]; })()")
      page.mouse.move(x: pt[0], y: pt[1])
      page.mouse.click(x: pt[0], y: pt[1]) if verb == "click"
    when "focus" then page.evaluate("void #{find}.querySelector(#{arg.to_json}).focus()")
    when "press" then page.keyboard.type(arg.to_sym)
    when "tab" then page.keyboard.type(:tab)
    when "wait" then sleep arg.to_f
    when "html" then puts page.evaluate("#{find}.outerHTML").gsub(/\s+/, " ")[0, 20_000]
    when "dump"
      puts JSON.pretty_generate(page.evaluate(<<~JS))
        [...#{find}.querySelectorAll(#{arg.to_json})].slice(0, 30).map(e => { const s = getComputedStyle(e); const r = e.getBoundingClientRect();
          return {tag: e.tagName, slot: e.dataset.slot, state: e.dataset.state, text: (e.innerText || "").slice(0, 30), cls: (e.getAttribute("class") || "").slice(0, 160),
                  box: [Math.round(r.width * 10) / 10, Math.round(r.height * 10) / 10], bg: s.backgroundColor, color: s.color, fill: s.fill,
                  border: s.borderTopWidth + " " + s.borderTopStyle + " " + s.borderTopColor, radius: s.borderRadius, shadow: s.boxShadow,
                  font: s.fontSize + "/" + s.lineHeight + " " + s.fontWeight, padding: s.padding, gap: s.gap, outline: s.outline, transition: s.transition}; })
      JS
    end
  end
  sleep 0.6
  page.evaluate(HIDE)
  box = page.evaluate("(() => { const e = #{find}; const r = e.getBoundingClientRect(); return {x: r.left + scrollX, y: r.top + scrollY, w: r.width, h: Math.min(r.height, 3000)}; })()")
  page.screenshot(path: out, area: { x: box["x"], y: box["y"], width: box["w"], height: box["h"] })
  puts "#{out}: #{box["w"].round}x#{box["h"].round} at window #{page.evaluate("innerWidth")}, dark #{page.evaluate("document.documentElement.classList.contains('dark')")}"
ensure
  browser.quit
end

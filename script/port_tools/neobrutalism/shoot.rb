# frozen_string_literal: true

# Screenshots one element of a neobrutalism.dev page with the site's fixed
# and sticky bars hidden (the banner and header over the preview), except
# those inside the element, so a sticky navbar being shot shows. SELECTOR
# defaults to the docs preview panel, [role="tabpanel"]; SELECTOR@N takes
# the Nth match (from 0). The window grows for a tall element. Steps run
# in order before the picture: click:CSS, hover:CSS, focus:CSS, tab,
# shifttab, type:TEXT, enter, wait:SECONDS and dump:CSS (prints the
# element's computed style). Run from the repository root:
#   bundle exec ruby script/port_tools/neobrutalism/shoot.rb URL OUT.png WIDTH [SELECTOR[@N]] [STEP ...]
require "ferrum"
require "json"

url, out, width, selector, *steps = ARGV
abort "usage: shoot.rb URL OUT.png WIDTH [SELECTOR] [step ...]" unless url && out
width = (width || 1280).to_i
selector = '[role="tabpanel"]' if selector.nil? || selector.empty? || selector == "-"
selector, nth = selector.split("@", 2)
nth = nth.to_i
FIND = "[...document.querySelectorAll(#{selector.to_json})][#{nth}]"

HIDE = <<~JS
  (() => {
    for (const el of document.querySelectorAll("body *")) {
      const pos = getComputedStyle(el).position;
      if ((pos === "fixed" || pos === "sticky") && !el.closest(#{selector.to_json})) el.style.setProperty("display", "none", "important");
    }
    const banner = document.querySelector("[data-hire-me-banner]");
    if (banner) banner.style.setProperty("display", "none", "important");
  })()
JS

browser = Ferrum::Browser.new(window_size: [ width, 1000 ], timeout: 60, process_timeout: 60)
begin
  page = browser.create_page
  page.go_to(url)
  sleep 3
  page.evaluate(HIDE)
  page.evaluate("void #{FIND}?.scrollIntoView({block: 'start'})")
  sleep 0.5
  steps.each do |step|
    verb, arg = step.split(":", 2)
    case verb
    when "click" then page.at_css(arg).click
    when "hover"
      pt = page.evaluate("(() => { const r = document.querySelector(#{arg.to_json}).getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2]; })()")
      page.mouse.move(x: pt[0], y: pt[1])
    when "focus" then page.evaluate("document.querySelector(#{arg.to_json}).focus()")
    when "tab" then page.keyboard.type(:tab)
    when "type" then page.keyboard.type(arg)
    when "enter" then page.keyboard.type(:enter)
    when "shifttab" then page.keyboard.type([ :shift, :tab ])
    when "wait" then sleep arg.to_f
    when "dump"
      puts JSON.pretty_generate(page.evaluate(<<~JS))
        (() => { const e = document.querySelector(#{arg.to_json}); if (!e) return null; const s = getComputedStyle(e); const r = e.getBoundingClientRect();
          return {box: [r.width, r.height], bg: s.backgroundColor, color: s.color, border: s.border, radius: s.borderRadius, shadow: s.boxShadow,
                  font: s.font, weight: s.fontWeight, padding: s.padding, transform: s.transform, outline: s.outline, transition: s.transition, borderWidth: s.borderWidth, translate: s.translate, borderBottom: s.borderBottom, lineHeight: s.lineHeight, fontSize: s.fontSize, height: s.height, gap: s.gap, panels: "\#{FIND}" && document.querySelectorAll(#{selector.to_json}).length}; })()
      JS
    end
  end
  sleep 0.6
  box = page.evaluate(<<~JS)
    (() => { const e = #{FIND}; if (!e) return null; const r = e.getBoundingClientRect();
      return {x: r.left + scrollX, y: r.top + scrollY, w: r.width, h: Math.min(r.height, 3000)}; })()
  JS
  abort "no element for #{selector}" unless box
  if box["y"] + box["h"] > 1000
    page.set_viewport(width: width, height: (box["y"] + box["h"]).ceil + 10)
    sleep 1.5
  end
  page.screenshot(path: out, area: { x: box["x"], y: box["y"], width: box["w"], height: box["h"] })
  puts "#{out}: #{box["w"].round}x#{box["h"].round}"
ensure
  browser.quit
end

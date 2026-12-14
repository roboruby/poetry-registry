# frozen_string_literal: true

# Opens a popup from docs preview panel PANEL (from 0) of a
# neobrutalism.dev docs page and records it: the window as OUT_BASE.png,
# and in OUT_BASE.txt the computed look of every data-slot outside the
# preview panels (the popup's portal), first of each kind, then __focus
# (the active element and whether it matches :focus-visible) and __lit
# (highlighted, selected and focus-visible elements). Steps run in order:
# click:CSS and rclick:CSS (a right click) inside the panel, where CSS "-"
# is the panel's first button or trigger; hover:CSS page-wide; key:NAME;
# type:TEXT; wait:SECONDS. Run from the repository root:
#   bundle exec ruby script/port_tools/neobrutalism/open_shot.rb ITEM PANEL WIDTH OUT_BASE click:-|rclick:CSS [hover:CSS] [STEP ...]
require "ferrum"
require "json"

item, panel, width, out_base, *steps = ARGV
abort "usage: open_shot.rb ITEM PANEL WIDTH OUT_BASE [step ...]" unless item && panel && out_base
width = (width || 1280).to_i
panel = panel.to_i
url = "https://www.neobrutalism.dev/docs/#{item}"

HIDE = <<~JS
  (() => {
    for (const el of document.querySelectorAll("body *")) {
      const pos = getComputedStyle(el).position;
      if ((pos === "fixed" || pos === "sticky") && !el.closest('[role="tabpanel"]') && !el.closest("[data-slot]")) el.style.setProperty("display", "none", "important");
    }
    const banner = document.querySelector("[data-hire-me-banner]");
    if (banner) banner.style.setProperty("display", "none", "important");
  })()
JS

DUMP = <<~JS
  (() => {
    const seen = {};
    const pick = (e) => { const s = getComputedStyle(e); const r = e.getBoundingClientRect();
      return {tag: e.tagName.toLowerCase(), box: [Math.round(r.width * 10) / 10, Math.round(r.height * 10) / 10], at: [Math.round(r.left), Math.round(r.top)],
              bg: s.backgroundColor, color: s.color, border: s.borderTopWidth + " " + s.borderTopStyle + " " + s.borderTopColor,
              outline: s.outlineWidth + " " + s.outlineStyle + " " + s.outlineColor, radius: s.borderRadius, shadow: s.boxShadow,
              font: s.fontSize + "/" + s.lineHeight + " " + s.fontWeight, padding: s.padding, gap: s.gap, opacity: s.opacity};
    };
    for (const e of document.querySelectorAll("[data-slot]")) {
      if (e.closest('[role="tabpanel"]') || e.closest('[data-slot^="tabs"]') || e.closest('[data-slot="pre-wrapper"]')) continue;
      const rr = e.getBoundingClientRect();
      if (rr.width === 0 && rr.height === 0 && !e.getAttribute("data-slot").endsWith("portal")) continue;
      const k = e.getAttribute("data-slot") + (e.dataset.variant ? ":" + e.dataset.variant : "") + (e.hasAttribute("data-highlighted") ? ":highlighted" : "") + (e.hasAttribute("data-disabled") ? ":disabled" : "");
      if (!seen[k]) seen[k] = pick(e);
    }
    const a = document.activeElement;
    const label = (e) => e ? (e.tagName.toLowerCase() + (e.getAttribute("data-slot") ? "[" + e.getAttribute("data-slot") + "]" : "") + (e.getAttribute("role") ? "(" + e.getAttribute("role") + ")" : "") + ' "' + (e.textContent || "").trim().slice(0, 40) + '"') : "none";
    seen.__focus = {active: label(a), visible: a ? a.matches(":focus-visible") : false};
    seen.__lit = Array.from(document.querySelectorAll("[data-highlighted], [aria-selected=true], :focus-visible")).map(label);
    return seen;
  })()
JS

def point(page, css)
  page.evaluate(<<~JS)
    (() => { const e = document.querySelector(#{css.to_json}); e.scrollIntoView({block: "center"}); const r = e.getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2]; })()
  JS
end

browser = Ferrum::Browser.new(window_size: [ width, 1000 ], timeout: 60, process_timeout: 60)
begin
  page = browser.create_page
  page.go_to(url)
  sleep 3
  page.evaluate(HIDE)
  scope = %([role="tabpanel"])
  page.evaluate("void document.querySelectorAll('#{scope}')[#{panel}].scrollIntoView({block: 'center'})")
  sleep 0.5
  steps.each do |step|
    verb, arg = step.split(":", 2)
    case verb
    when "click", "rclick", "hover"
      css = if verb == "hover" then arg
      else
              arg == "-" ? nil : arg
      end
      pt = if css && verb == "hover"
             point(page, css)
      else
             page.evaluate(<<~JS)
               (() => { const p = document.querySelectorAll('#{scope}')[#{panel}]; const e = #{css ? "p.querySelector(#{css.to_json})" : "p.querySelector('button, [data-slot$=\"trigger\"]')"};
                 e.scrollIntoView({block: "center"}); const r = e.getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2]; })()
             JS
      end
      page.mouse.move(x: pt[0], y: pt[1])
      sleep 0.2
      if verb == "click" then page.mouse.click(x: pt[0], y: pt[1])
      elsif verb == "rclick" then page.mouse.click(x: pt[0], y: pt[1], button: :right)
      end
    when "key" then page.keyboard.type(arg.downcase.to_sym)
    when "type" then page.keyboard.type(arg)
    when "wait" then sleep arg.to_f
    end
    sleep 0.3
  end
  sleep 0.8
  view = page.evaluate("[scrollX, scrollY, innerWidth, innerHeight]")
  page.screenshot(path: "#{out_base}.png", area: { x: view[0], y: view[1], width: view[2], height: view[3] })
  File.write("#{out_base}.txt", page.evaluate(DUMP).map { |k, v| "#{k}: #{JSON.generate(v)}" }.join("\n") + "\n")
  puts "#{out_base}.png"
ensure
  browser.quit
end

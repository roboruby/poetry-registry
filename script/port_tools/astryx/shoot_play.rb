# frozen_string_literal: true

# Opens a template in the docs site's playground (its preview is an
# iframe; a 2200 px window gives a pane wider than 1024 px) at WIDTH x
# HEIGHT in a colour scheme, then runs STEPS inside the preview frame, in
# order: "click:SEL" clicks the element (element.click() in the frame),
# "focus:SEL" focuses it, "type:TEXT" types into the focused element,
# "key:NAME" presses a key (Enter, Tab, Escape, ArrowDown), "wait:SECS"
# waits, "dump:SEL" prints the element's outerHTML (cut at 3000 chars).
# SEL is CSS, or text=WORDS for the smallest visible element whose own
# text is WORDS. Saves a picture of the window. Run it with the
# repository's bundle:
#   bundle exec ruby script/port_tools/astryx/shoot_play.rb TEMPLATE OUT.png WIDTH HEIGHT light|dark [STEP ...]
require "ferrum"
require "json"

template, out, width, height, scheme, *steps = ARGV
browser = Ferrum::Browser.new(window_size: [ width.to_i, height.to_i ], timeout: 60, process_timeout: 60)
FIND = <<~JS
  (sel) => sel.startsWith("text=")
    ? [...document.querySelectorAll("button, a, span, div, label, p, h1, h2, h3, h4, [role]")].filter((e) => e.innerText && e.innerText.trim() === sel.slice(5) && e.getBoundingClientRect().width > 2).sort((a, b) => a.getBoundingClientRect().width * a.getBoundingClientRect().height - b.getBoundingClientRect().width * b.getBoundingClientRect().height)[0]
    : document.querySelector(sel)
JS
begin
  page = browser.create_page
  page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: scheme || "light" } ])
  page.go_to("https://astryx.atmeta.com/playground?template=#{template}")
  sleep 12
  frame = page.frames.find { |f| f != page.main_frame && f.url.to_s.start_with?("http") } || page.frames.last
  puts "frame: #{frame.url}"
  steps.each do |step|
    action, arg = step.split(":", 2)
    case action
    when "wait" then sleep arg.to_f
    when "type"
      page.keyboard.type(arg)
      sleep 0.6
    when "key"
      page.keyboard.type(arg.downcase.to_sym)
      sleep 0.6
    when "dump"
      puts "DUMP #{arg}:\n#{frame.evaluate("((#{FIND})(#{arg.to_json}) || {outerHTML: 'MISSING'}).outerHTML").to_s[0, 3000]}"
    when "click", "focus"
      ok = frame.evaluate(<<~JS)
        (() => { const el = (#{FIND})(#{arg.to_json}); if (!el) return false;
          el.scrollIntoView({ block: "center" }); #{action == "click" ? "el.click()" : "el.focus()"}; return true; })()
      JS
      puts "#{action} #{arg}: #{ok ? "ok" : "MISSING"}"
      sleep 1
    end
  end
  page.screenshot(path: out)
  puts "saved #{out}"
ensure
  browser.quit
end

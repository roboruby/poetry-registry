# frozen_string_literal: true

# Opens one of the library's docs pages in the light scheme at WIDTH,
# then for each STEP in order: "click:SEL" clicks, "hover:SEL" moves the
# pointer onto it, "focus:SEL" focuses it (each scrolled to the centre
# first, 1.2 s apart), "type:TEXT" types TEXT into the focused element,
# "key:NAME" presses a key (Tab, Enter, Escape, ArrowDown, ArrowUp),
# "wait:SECONDS" waits, and "dump:SEL" prints the outerHTML of the first
# match (cut at 3000 chars). SEL is CSS, or text=WORDS for the smallest
# element whose own text is WORDS. A bare SEL is a click. Saves a picture
# of the window. Run it with the repository's bundle:
#   bundle exec ruby script/port_tools/astryx/shoot_state.rb URL OUT.png WIDTH [STEP ...]
require "ferrum"
require "json"

url, out, width, *steps = ARGV
abort "usage: shoot_state.rb URL OUT.png WIDTH [STEP ...]" unless url && out
width = (width || 1280).to_i
browser = Ferrum::Browser.new(window_size: [ width, 900 ], timeout: 40, process_timeout: 40)
FIND = <<~JS
  (sel) => sel.startsWith("text=")
    ? [...document.querySelectorAll("button, a, time, [role], span, div, label, input")].filter((e) => e.innerText && e.innerText.trim() === sel.slice(5) && e.getBoundingClientRect().width > 2 && e.getBoundingClientRect().height > 2).sort((a, b) => a.getBoundingClientRect().width * a.getBoundingClientRect().height - b.getBoundingClientRect().width * b.getBoundingClientRect().height)[0]
    : document.querySelector(sel)
JS
begin
  page = browser.create_page
  page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" } ])
  page.go_to(url)
  sleep 3
  steps.each do |step|
    action, arg = step.match?(/\A(click|hover|focus|type|key|wait|dump):/) ? step.split(":", 2) : [ "click", step ]
    case action
    when "type"
      page.keyboard.type(arg)
      puts "typed #{arg}"
      sleep 0.8
      next
    when "key"
      page.keyboard.type(arg.downcase.to_sym)
      puts "key #{arg}"
      sleep 0.8
      next
    when "wait"
      sleep arg.to_f
      next
    when "dump"
      html = page.evaluate("((#{FIND})(#{arg.to_json}) || {outerHTML: 'MISSING'}).outerHTML")
      puts "DUMP #{arg}:\n#{html.to_s[0, 3000]}"
      next
    end
    box = page.evaluate(<<~JS)
      (() => {
        const el = (#{FIND})(#{arg.to_json});
        if (!el) return null;
        el.scrollIntoView({ block: "center" });
        const r = el.getBoundingClientRect();
        if (#{action.to_json} === "focus") el.focus();
        return [r.left + r.width / 2, r.top + r.height / 2];
      })()
    JS
    unless box
      puts "MISSING #{arg}"
      next
    end
    sleep 0.4
    x, y = box
    page.mouse.move(x: x, y: y)
    page.mouse.click(x: x, y: y) if action == "click"
    puts "#{action} #{arg} at #{x.round},#{y.round}"
    sleep 1.2
  end
  page.screenshot(path: out)
  puts "saved #{out}"
ensure
  browser.quit
end

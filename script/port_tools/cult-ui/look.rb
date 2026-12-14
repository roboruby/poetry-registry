# frozen_string_literal: true

# Shoots an original's docs preview on the library's site in the light
# scheme (the site stores a dark theme and shows it whatever scheme is
# emulated, so this sets localStorage.theme and reloads), at a width, and
# can run a script on the page first. --dark shoots the site's default.
# The picture goes to --out (tmp/port_tools/cult-ui/shots by default) as
# ITEM-light[-WIDTH][-LABEL].png. Run it with the repository's bundle:
#   bundle exec ruby script/port_tools/cult-ui/look.rb ITEM [--width=390] [--dark] [--wait=3] [--js=FILE] [--label=x] [--out=DIR]
require "ferrum"
require "fileutils"

item = ARGV.find { |a| !a.start_with?("--") }
abort "usage: look.rb ITEM [--width=N] [--dark] [--wait=S] [--js=FILE] [--label=x] [--out=DIR]" unless item
opt = ->(name, default) { ARGV.find { |a| a.start_with?("--#{name}=") }&.split("=", 2)&.last || default }
width = opt.("width", "1280").to_i
wait = opt.("wait", "3").to_f
dark = ARGV.include?("--dark")
label = opt.("label", nil)
js = opt.("js", nil)
shots = opt.("out", File.expand_path("../../../tmp/port_tools/cult-ui/shots", __dir__))
FileUtils.mkdir_p(shots)

browser = Ferrum::Browser.new(window_size: [ width, 1000 ], timeout: 40, process_timeout: 40)
begin
  page = browser.create_page
  url = "https://www.cult-ui.com/docs/components/#{item}"
  page.go_to(url)
  page.evaluate("localStorage.setItem('theme', #{dark ? '"dark"' : '"light"'})")
  page.go_to(url)
  sleep wait
  page.evaluate(dark ? "document.documentElement.classList.add('dark')" : "document.documentElement.classList.remove('dark')")
  out = page.evaluate(File.read(js)) if js
  puts "script: #{out.inspect}" if js
  sleep 0.6
  box = page.evaluate(<<~JS)
    (() => {
      const el = [...document.querySelectorAll('[class*="preview" i]')].find(e => { const r = e.getBoundingClientRect(); return r.width > 240 && r.height > 120 });
      if (!el) return null;
      el.scrollIntoView({block: "start"});
      const r = el.getBoundingClientRect();
      return {x: r.left + scrollX, y: r.top + scrollY, w: r.width, h: Math.min(r.height, 1800)};
    })()
  JS
  sleep 0.6
  name = "#{item}-#{dark ? "dark" : "light"}#{"-#{width}" unless width == 1280}#{"-#{label}" if label}.png"
  file = File.join(shots, name)
  if box
    page.screenshot(path: file, area: { x: box["x"], y: box["y"], width: box["w"], height: box["h"] })
  else
    page.screenshot(path: file)
  end
  puts "#{file} #{box.inspect}"
ensure
  browser.quit
end

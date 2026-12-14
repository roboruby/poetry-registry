# frozen_string_literal: true

# Prints the library site's colour tokens as computed inside a docs
# preview, in the light and the dark theme (each raw value and the colour
# it resolves to), read on the badge page. Run from the repository root:
#   bundle exec ruby script/port_tools/reui/site_vars.rb
require "ferrum"
require "json"

VARS = %w[--background --foreground --primary --primary-foreground --secondary --muted --muted-foreground --accent --border --input --ring
          --destructive --destructive-foreground --success --success-foreground --info --info-foreground --warning --warning-foreground
          --invert --invert-foreground --focus --focus-foreground --radius].freeze
browser = Ferrum::Browser.new(window_size: [ 1280, 1000 ], timeout: 60, process_timeout: 60)
begin
  page = browser.create_page
  %w[light dark].each do |scheme|
    page.go_to("https://reui.io/docs/components/radix/badge")
    page.evaluate("localStorage.setItem('theme', #{scheme.to_json})")
    page.refresh
    sleep 4
    res = page.evaluate(<<~JS)
      (() => { const el = document.querySelector('[data-slot="docs-live-preview"]') || document.documentElement; const s = getComputedStyle(el);
        const probe = document.createElement("span"); el.appendChild(probe);
        const out = {};
        for (const v of #{VARS.to_json}) { const raw = s.getPropertyValue(v).trim(); probe.style.color = raw ? `var(${v})` : ""; out[v] = raw + (raw ? "  => " + getComputedStyle(probe).color : ""); }
        probe.remove(); return out; })()
    JS
    puts "== #{scheme}"
    res.each { |k, v| puts "#{k}: #{v}" }
  end
ensure
  browser.quit
end

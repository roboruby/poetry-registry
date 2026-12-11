# frozen_string_literal: true

# At a desktop width: each shell lays out its regions (the side navigation
# beside main, the bar across the top), the elevated corner shows only with
# both navigations, the toggle is hidden, and the skip link, focused and
# followed, shows itself and then moves focus to main.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
showcase = "#astryx-app-shell-showcase"
both = "#astryx-app-shell-both"
box = ->(selector) { js(%(((r) => [r.left, r.top, r.width, r.height].map(Math.round))(document.querySelector(#{selector.to_json}).getBoundingClientRect()))) }
style = ->(selector, property, pseudo = nil) { js(%(getComputedStyle(document.querySelector(#{selector.to_json}), #{pseudo.to_json})[#{property.to_json}])) }
skip = %(#{showcase} [data-slot="astryx-component-app-shell-skip-link"])
main = %(#{showcase} main)

expect("the showcase holds its side navigation and a main landmark") do
  count(%(#{showcase} [data-slot="astryx-component-app-shell-side"] > nav[data-slot="astryx-component-side-nav"])) == 1 &&
    count(%(#{showcase} main[data-slot="astryx-component-app-shell-main"][tabindex="-1"])) == 1
end
expect("the side navigation is 260px wide and main starts where it ends") do
  side = box.call(%(#{showcase} [data-slot="astryx-component-side-nav"]))
  content = box.call(%(#{showcase} [data-slot="astryx-component-app-shell-content"]))
  side[2] == 260 && content[0] == side[0] + 260
end
expect("main has the content padding, 24px") { style.call(main, "paddingTop") == "24px" && style.call(main, "paddingLeft") == "24px" }
expect("the toggle is hidden at a desktop width") do
  js(%(Array.from(document.querySelectorAll(".astryx-component-app-shell-toggle")).every((t) => getComputedStyle(t).display === "none")))
end
expect("the side panel is the wash and the content the surface, which differ") do
  wash = style.call(%(#{showcase} [data-slot="astryx-component-app-shell-side"]), "backgroundColor")
  surface = style.call(%(#{showcase} [data-slot="astryx-component-app-shell-content"]), "backgroundColor")
  wash != surface && wash != "rgba(0, 0, 0, 0)" && surface != "rgba(0, 0, 0, 0)"
end
expect("with both navigations the bar spans the width over the side panel and main") do
  bar = box.call(%(#{both} [data-slot="astryx-component-app-shell-header"]))
  side = box.call(%(#{both} [data-slot="astryx-component-app-shell-side"]))
  shell = box.call(%(#{both} .astryx-component-app-shell))
  bar[2] == shell[2] && side[1] == bar[1] + bar[3] && count(%(#{both} [data-slot="astryx-component-top-nav-start"] > a)) == 3
end
expect("elevated with both navigations rounds the content's top-start corner; with one it is square") do
  style.call(%(#{both} [data-slot="astryx-component-app-shell-content"]), "borderTopLeftRadius", "::before") != "0px" &&
    style.call(%(#{showcase} [data-slot="astryx-component-app-shell-content"]), "content", "::before") == "none"
end
expect("section draws a rule under the bar and beside the side panel") do
  style.call(%(#astryx-app-shell-section [data-slot="astryx-component-app-shell-header"]), "borderBottomWidth") == "1px" &&
    style.call(%(#astryx-app-shell-section [data-slot="astryx-component-app-shell-side"]), "borderRightWidth") == "1px"
end

expect("the skip link is out of sight at rest") { box.call(skip)[2] <= 1 }
focus skip
expect("focused, it shows at the window's top start") { soon.call { style.call(skip, "position") == "fixed" && box.call(skip)[2] > 50 } }
press "Enter"
expect("followed, it moves focus to main") { soon.call { js("document.activeElement.id") == attr(main, "id") } }
expect("the address keeps no fragment") { js("location.hash") == "" }

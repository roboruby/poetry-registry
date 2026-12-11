# frozen_string_literal: true

# A top nav is a <nav> named by its label. Tab walks its items, then the
# end buttons, in order; the current page carries aria-current="page";
# hover tints an item that is not the current page, only where the
# pointer hovers; a disabled item keeps its tab stop and does nothing.
# Every link and button in the demo takes its click.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end
fill = ->(selector) { js("getComputedStyle(document.querySelector(#{selector.to_json})).backgroundColor") }
clear = "rgba(0, 0, 0, 0)"

bar = "#astryx-component-top-nav-default"
item = ->(n) { "#{bar} [data-slot='astryx-component-top-nav-start'] > :nth-child(#{n})" }
expect("the bar is a <nav> named by its label") { js("document.querySelector(#{bar.to_json}).tagName") == "NAV" && attr(bar, "aria-label") == "Main navigation" }
expect("each region carries its own slot") do
  %w[left heading start end].all? { |region| count("#{bar} [data-slot='astryx-component-top-nav-#{region}']") == 1 } &&
    count("#{bar} [data-slot='astryx-component-top-nav-center']").zero?
end
expect("the current page carries aria-current=page, the others none") do
  attr(item.(1), "aria-current") == "page" && attr(item.(2), "aria-current").nil? && attr(item.(3), "aria-current").nil?
end

# Counted on the document, so every click on a demo control is seen. A
# link to "#" goes nowhere, and is held back so the page's own visit for
# it cannot land after the next link's and undo that link's address.
js(%(void (() => { window.topNavClicks = [];
  document.addEventListener("click", (event) => { const control = event.target.closest("a, button"); if (!control) return;
    window.topNavClicks.push(control.getAttribute("aria-label") || control.textContent.trim());
    if (control.getAttribute("href") === "#") event.preventDefault(); }, true); })()))
clicks = -> { js("window.topNavClicks.slice()") }

# Tab from just before the bar: its three items, then its three buttons.
js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-top-nav-probe-before"; before.textContent = "Before";
  const nav = document.querySelector(#{bar.to_json}); nav.parentElement.insertBefore(before, nav); before.focus(); })()))
order = []
6.times do
  press "Tab"
  sleep 0.1
  order << js("document.activeElement.getAttribute('aria-label') || document.activeElement.textContent.trim()")
end
expect("Tab reaches Home, Products and About, then Search, Notifications and Profile") do
  order == %w[Home Products About Search Notifications Profile]
end
js(%(void document.getElementById("astryx-component-top-nav-probe-before").remove()))
focus item.(1)
press "Tab"
expect("keyboard focus draws a 2px ring on an item") do
  soon.call { js("(() => { const s = getComputedStyle(document.activeElement); return s.outlineStyle + ' ' + s.outlineWidth + ' ' + s.outlineOffset })()") == "solid 2px 3px" }
end

# Hover: the tint is a rule only a hovering pointer reaches.
expect("the item's hover rule sits under (hover: hover)") do
  js(%((() => { const found = [];
    const walk = (rules, media) => { for (const rule of rules) {
      if (rule.cssRules && !rule.selectorText) walk(rule.cssRules, rule.media ? rule.media.mediaText : media);
      else if (rule.selectorText && rule.selectorText.includes("astryx-component-top-nav-item") && rule.selectorText.includes(":hover")) found.push(media || ""); } };
    for (const sheet of document.styleSheets) { try { walk(sheet.cssRules, null) } catch (e) {} }
    return found.length > 0 && found.every((media) => media.includes("hover: hover")) })()))
end
selected_rest = fill.(item.(1))
hover item.(2)
expect("hovering an item that is not the current page tints it") { soon.call { fill.(item.(2)) != clear } }
hover item.(1)
expect("hovering the current page keeps its own fill") { stays.call { fill.(item.(1)) == selected_rest } && selected_rest != clear }
expect("and the item left behind loses its tint") { soon.call { fill.(item.(2)) == clear } }

# A disabled item keeps its tab stop, has no address and does nothing.
disabled = "#astryx-component-top-nav-billing"
expect("a disabled item is a link with no address, aria-disabled and a tab stop") do
  attr(disabled, "href").nil? && attr(disabled, "aria-disabled") == "true" && attr(disabled, "tabindex") == "0" && attr(disabled, "role") == "link"
end
hover disabled
expect("hovering a disabled item paints nothing") { stays.call { fill.(disabled) == clear } }
js(%(void history.replaceState(null, "", location.pathname + location.search)))
before = clicks.call.size
click disabled
expect("clicking a disabled item follows nothing") { stays.call { js("location.hash") == "" } }

# Every control once: each takes the click, and each link goes where it says.
# Each control is found and marked right before its click.
all_controls = %([...document.querySelectorAll('[data-slot="astryx-component-top-nav"] :is(a[href], button)')])
controls = js(%(#{all_controls}.map((el, i) => [i, el.getAttribute("href"), el.getAttribute("aria-label") || el.textContent.trim()])))
note("controls", controls.size)
controls.each do |index, href, name|
  js(%(void history.replaceState(null, "", location.pathname + location.search)))
  selector = "[data-top-nav-probe='#{index}']"
  soon.call do
    js(%((() => { const el = #{all_controls}[#{index}]; if (!el) return false;
      el.setAttribute("data-top-nav-probe", "#{index}"); el.scrollIntoView({ block: "center" }); return true; })()))
  end
  click selector
  expect("#{name} takes its click") { soon.call { clicks.call.last == name } }
  next unless href && href != "#"

  expect("#{name} goes to #{href}") { soon.call { js("location.hash") == href } }
end
expect("the disabled item took no click") { clicks.call.size - before == controls.size }
expect("an item without an address is a button that keeps the host's attributes") do
  js(%(document.querySelector("#astryx-component-top-nav-team").type)) == "button" && attr("#astryx-component-top-nav-team", "data-top-nav-action") == "team"
end
expect("an icon-only item is named by its label") do
  attr("#astryx-component-top-nav-settings", "aria-label") == "Settings" && text("#astryx-component-top-nav-settings").strip.empty?
end

# frozen_string_literal: true

# At a desktop width: each shell lays out its regions (the side navigation
# beside main, the bar across the top), the elevated corner shows only with
# both navigations, the toggle is hidden, and the skip link, focused and
# followed, shows itself and then moves focus to main. The long heading
# shows whole.
#
# At a phone's width (script/probe --width 390): each bar is one row
# inside its frame, the heading yielding first, cut with an ellipsis,
# while the end content keeps its full width and the toggle stays in
# view; nothing scrolls sideways.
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

long = "#astryx-app-shell-long"
phone = js("window.innerWidth").to_i < 768

unless phone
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

  expect("at a desktop width the long heading shows whole, beside its two links") do
    title = %(#{long} [data-slot="astryx-component-top-nav-heading-title"])
    js(%(((t) => t.scrollWidth <= t.clientWidth)(document.querySelector(#{title.to_json})))) &&
      count(%(#{long} [data-slot="astryx-component-top-nav-start"] > a)) == 2
  end
else
  # Each bar's links and buttons, the toggle among them: how many rows they
  # make, which lie outside the bar, whether two overlap, whether the
  # heading's name is cut, and whether the end content holds its own width.
  bar = lambda do |shell|
    js(<<~JS)
      (() => {
        const shell = document.querySelector(#{shell.to_json});
        const bar = shell.querySelector('[data-slot="astryx-component-app-shell-bar"]');
        const frame = bar.getBoundingClientRect();
        const named = (item) => item.getAttribute("aria-label") || item.textContent.trim();
        const items = Array.from(bar.querySelectorAll(':scope > nav :is(a, button), .astryx-component-app-shell-toggle')).filter((item) => item.getBoundingClientRect().width > 0);
        const boxes = items.map((item) => item.getBoundingClientRect());
        const title = bar.querySelector(':scope > nav [data-slot="astryx-component-top-nav-heading-title"]');
        const end = bar.querySelector(':scope > nav > [data-slot="astryx-component-top-nav-end"]');
        return {
          names: items.map(named),
          rows: new Set(boxes.map((box) => Math.round((box.top + box.bottom) / 2 / 8))).size,
          outside: items.filter((item, index) => boxes[index].left < frame.left - 0.5 || boxes[index].right > frame.right + 0.5).map(named),
          overlap: [...boxes].sort((a, b) => a.left - b.left).some((box, index, all) => index > 0 && all[index - 1].right > box.left + 0.5),
          cut: title ? title.scrollWidth > title.clientWidth : null,
          endHolds: end ? end.scrollWidth <= Math.ceil(end.getBoundingClientRect().width) : null,
          height: Math.round(frame.height)
        };
      })()
    JS
  end

  expect("the long heading's bar is one row: the logo, Search, Invite and the toggle, inside the bar") do
    (got = bar.call(long)) && got["rows"] == 1 && got["outside"].empty? && !got["overlap"] &&
      got["names"].last(3) == [ "Search", "Invite", "Open navigation" ]
  end
  expect("its heading yields first, its name cut with an ellipsis") do
    bar.call(long)["cut"] == true &&
      style.call(%(#{long} [data-slot="astryx-component-top-nav-heading-title"]), "textOverflow") == "ellipsis"
  end
  expect("and the end content keeps its full width") { bar.call(long)["endHolds"] == true }
  note("the long heading's bar", bar.call(long))
  %w[#astryx-app-shell-both #astryx-app-shell-banner #astryx-app-shell-top #astryx-app-shell-section #astryx-app-shell-wash].each do |shell|
    expect("#{shell}'s bar is one row inside its frame, the toggle in view") do
      (got = bar.call(shell)) && got["rows"] == 1 && got["outside"].empty? && !got["overlap"] && got["names"].last == "Open navigation"
    end
  end
  expect("nothing scrolls sideways") { js("document.documentElement.scrollWidth <= window.innerWidth") }
  # The picture is of the first window: the sections before the long
  # heading's step aside for it.
  js(<<~JS)
    void (() => {
      const section = document.querySelector(#{long.to_json}).closest("section");
      let before = section.previousElementSibling;
      while (before) { before.style.display = "none"; before = before.previousElementSibling; }
    })()
  JS
  wait 0.3
  shot("phone-long-heading")
end

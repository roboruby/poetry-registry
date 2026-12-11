# frozen_string_literal: true

# The pagination's behaviour: numbered pages move with previous, next and
# a page button, the window and the ellipses following, and stop at the
# ends, where the control stays focusable, refuses the press and shows no
# tooltip; the count variant's range follows; the dots move with the arrow
# keys, Home and End, wrapping, and the page follows the focus; a click
# on a review's dot shows that review; the page box commits on Enter and
# holds the number between 1 and the last page; a page size choice counts
# again from page 1; every move dispatches the change event with the page;
# a disabled pagination refuses everything; links carry each page's
# address.
nav = ->(name) { "#astryx-pagination-demo-#{name}" }
control = ->(name, kind) { "#{nav.call(name)} [data-control='#{kind}']" }
page_button = ->(name, page) { "#{nav.call(name)} [data-control='page'][data-page='#{page}']:not([hidden])" }
dot = ->(name, page) { "#{nav.call(name)} [data-control='dot'][data-page='#{page}']" }
shown = lambda do |name|
  js(%(Array.from(document.querySelectorAll("#{nav.call(name)} [data-control='page'], #{nav.call(name)} [data-slot='astryx-component-pagination-ellipsis']")) ) +
     %(.filter((element) => !element.hidden).map((element) => (element.textContent || "").trim()).join(" ")))
end
current = ->(name) { js(%(document.querySelector("#{nav.call(name)} [aria-current='page']")?.textContent.trim() ?? null)) }
checked = ->(name) { js(%(document.querySelector("#{nav.call(name)} [role='radio'][aria-checked='true']")?.dataset.page ?? null)) }
info = ->(name) { text("#{nav.call(name)} [data-slot='astryx-component-pagination-info']") }
disabled = ->(name, kind) { attr(control.call(name, kind), "aria-disabled") == "true" }
reach = lambda do |selector|
  js(%(void document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" })))
  sleep 0.2
end
tips = -> { js(%(Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).filter((tip) => tip.getBoundingClientRect().width > 0).map((tip) => tip.textContent.trim()))) }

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

# Counted on the document, so every event is seen.
js(%(void (() => { window.astryxPaginationChanges = []; window.astryxPaginationSizes = [];
  document.addEventListener("community--astryx-component-pagination:change", (event) => { window.astryxPaginationChanges.push([event.target.id, event.detail.page]); });
  document.addEventListener("community--astryx-component-pagination:page-size-change", (event) => { window.astryxPaginationSizes.push([event.target.id, event.detail.pageSize]); }); })()))
changes = -> { js("window.astryxPaginationChanges") }
sizes = -> { js("window.astryxPaginationSizes") }
last_change = -> { changes.call.last }

# The landmark and the server's window.
expect("each pagination is a nav landmark named by its label") do
  js(%(document.querySelector("#{nav.call("pages")}").tagName)) == "NAV" && attr(nav.call("pages"), "aria-label") == "Pages pagination"
end
expect("page 3 of 20 shows 1 2 3 4 5 … 20, page 3 current") { shown.call("pages") == "1 2 3 4 5 … 20" && current.call("pages") == "3" }
expect("page buttons are named for their page") { attr(page_button.call("pages", 5), "aria-label") == "Go to page 5" }

# Next, then a page button, then the end.
click(control.call("pages", "next"))
expect("next moves to page 4, the window round it") { soon.call { current.call("pages") == "4" && shown.call("pages") == "1 … 3 4 5 … 20" } }
expect("and dispatches the change with page 4") { last_change.call == [ "astryx-pagination-demo-pages", 4 ] }
click(page_button.call("pages", 5))
expect("a page button moves to its page") { soon.call { current.call("pages") == "5" && shown.call("pages") == "1 … 4 5 6 … 20" } }
expect("and focus stays on the button holding that page") { soon.call { js("document.activeElement?.dataset.page") == "5" } }
click(page_button.call("pages", 20))
expect("the last page shows 1 … 16 17 18 19 20 and next is aria-disabled") do
  soon.call { current.call("pages") == "20" && shown.call("pages") == "1 … 16 17 18 19 20" && disabled.call("pages", "next") }
end
before = changes.call.size
click(control.call("pages", "next"))
expect("next at the end refuses the press and dispatches nothing") { stays.call { current.call("pages") == "20" && changes.call.size == before } }
focus(control.call("pages", "next"))
expect("and stays focusable, a button without the native disabled") do
  js(%((() => { const next = document.querySelector("#{control.call("pages", "next")}"); return document.activeElement === next && !next.disabled && next.tagName === "BUTTON"; })()))
end
expect("with no tooltip, on focus or hover") do
  hover(control.call("pages", "next"))
  stays.call { tips.call.empty? }
end
click(control.call("pages", "previous"))
expect("previous moves back to page 19 and next is available again") do
  soon.call { current.call("pages") == "19" && !disabled.call("pages", "next") }
end
hover(control.call("pages", "previous"))
expect("hovering an available chevron shows its name above it") { soon.call { tips.call.include?("Go to previous page") } }

# The count variant: the range follows, previous stops at page 1.
reach.call(nav.call("count"))
expect("count shows 21–40 of 200 on page 2") { info.call("count") == "21–40 of 200" }
click(control.call("count", "previous"))
expect("previous moves to 1–20 of 200 and is then aria-disabled") { soon.call { info.call("count") == "1–20 of 200" && disabled.call("count", "previous") } }
before = changes.call.size
click(control.call("count", "previous"))
expect("previous at page 1 refuses the press") { stays.call { info.call("count") == "1–20 of 200" && changes.call.size == before } }

# Compact.
reach.call(nav.call("compact"))
click(control.call("compact", "next"))
expect("compact's next shows Page 6 of 10") { soon.call { info.call("compact") == "Page 6 of 10" } }

# The dots: one Tab stop, arrows and Home and End, wrapping; the page follows.
reach.call(nav.call("dots"))
expect("the dots are a radio group with page 3 checked and the only Tab stop") do
  attr("#{nav.call("dots")} [role='radiogroup']", "aria-label") == "Page indicators" && checked.call("dots") == "3" &&
    js(%(Array.from(document.querySelectorAll("#{nav.call("dots")} [role='radio']")).filter((dot) => dot.tabIndex === 0).map((dot) => dot.dataset.page))) == [ "3" ]
end
focus(dot.call("dots", 3))
press("ArrowRight")
expect("ArrowRight moves the focus to dot 4 and the page follows") do
  soon.call { checked.call("dots") == "4" && js("document.activeElement?.dataset.page") == "4" }
end
expect("dispatching the change with page 4") { last_change.call == [ "astryx-pagination-demo-dots", 4 ] }
press("End")
expect("End goes to the last dot") { soon.call { checked.call("dots") == "8" } }
press("ArrowRight")
expect("ArrowRight from the last wraps to the first") { soon.call { checked.call("dots") == "1" } }
press("ArrowLeft")
expect("ArrowLeft from the first wraps to the last") { soon.call { checked.call("dots") == "8" } }
press("Home")
expect("Home goes to the first, which becomes the Tab stop") do
  soon.call { checked.call("dots") == "1" && attr(dot.call("dots", 1), "tabindex") == "0" && attr(dot.call("dots", 8), "tabindex") == "-1" }
end
click(dot.call("dots", 6))
expect("a click on a dot moves the page there") { soon.call { checked.call("dots") == "6" } }

# The reviews follow their dots.
reach.call(nav.call("reviews"))
expect("the first review shows") { soon.call { visible?(text: "Jeannie Grant") && !visible?(text: "Derval Russell") } }
click(dot.call("reviews", 2))
expect("the second dot shows the second review") { soon.call { visible?(text: "Derval Russell") && !visible?(text: "Jeannie Grant") } }

# The page box.
box = "#astryx-pagination-demo-input-page"
reach.call(nav.call("input"))
expect("the box is named Go to page, shows 1, between Page and / 10") do
  value(box) == "1" && text("#{nav.call("input")} [data-slot='astryx-component-pagination-input-total']") == "/ 10" &&
    js(%(document.getElementById(document.querySelector("#{box}").getAttribute("aria-labelledby")?.split(" ")[0])?.textContent)) == "Go to page"
end
expect("first and previous are aria-disabled on page 1") { disabled.call("input", "first") && disabled.call("input", "previous") }
focus(box)
js(%(void document.querySelector("#{box}").select()))
type("7")
press("Enter")
expect("typing 7 and Enter goes to page 7") { soon.call { last_change.call == [ "astryx-pagination-demo-input", 7 ] && !disabled.call("input", "previous") } }
js(%(void document.querySelector("#{box}").select()))
type("99")
press("Enter")
expect("99 is held at the last page, 10, and next and last turn aria-disabled") do
  soon.call { last_change.call == [ "astryx-pagination-demo-input", 10 ] && value(box) == "10" && disabled.call("input", "next") && disabled.call("input", "last") }
end
click(control.call("input", "first"))
expect("first goes back to page 1 and writes 1 in the box") { soon.call { value(box) == "1" && last_change.call == [ "astryx-pagination-demo-input", 1 ] } }

# The page size.
trigger = "#astryx-pagination-demo-size-page-size"
reach.call(nav.call("size"))
expect("the page size selector shows 10, named Items per page, before 1–10 of 350") do
  text(trigger).include?("10") && info.call("size") == "1–10 of 350"
end
click(control.call("size", "next"))
expect("next shows 11–20 of 350") { soon.call { info.call("size") == "11–20 of 350" } }
click(trigger)
click("#{trigger}-listbox [role='option'][data-value='50']")
expect("choosing 50 dispatches the page size, then page 1") do
  soon.call { sizes.call.last == [ "astryx-pagination-demo-size", 50 ] && last_change.call == [ "astryx-pagination-demo-size", 1 ] }
end
expect("and the range counts 1–50 of 350") { soon.call { info.call("size") == "1–50 of 350" } }

# Step, cursor, disabled, links.
reach.call(nav.call("step"))
click(control.call("step", "next"))
expect("a step of 5 moves to Page 6 of 50, next named Go forward 5 pages") do
  soon.call { info.call("step") == "Page 6 of 50" } && attr(control.call("step", "next"), "aria-label") == "Go forward 5 pages"
end
reach.call(nav.call("cursor"))
expect("with no total, previous and next are both available on page 2") { !disabled.call("cursor", "previous") && !disabled.call("cursor", "next") }
reach.call(nav.call("disabled"))
before = changes.call.size
click(page_button.call("disabled", 4))
expect("a disabled pagination refuses a page button") { stays.call { current.call("disabled") == "2" && changes.call.size == before } }
expect("its controls are aria-disabled and dimmed") do
  attr(page_button.call("disabled", 4), "aria-disabled") == "true" &&
    js(%(getComputedStyle(document.querySelector("#{page_button.call("disabled", 4)}")).opacity)) == "0.5"
end
expect("links carry each page's address, the unavailable previous is a button") do
  attr(control.call("links", "next"), "href") == "#results-page-2" && attr(page_button.call("links", 12), "href") == "#results-page-12" &&
    js(%(document.querySelector("#{control.call("links", "previous")}").tagName)) == "BUTTON" && disabled.call("links", "previous")
end
click(control.call("links", "next"))
expect("following a link dispatches the change with its page") { soon.call { last_change.call == [ "astryx-pagination-demo-links", 2 ] } }

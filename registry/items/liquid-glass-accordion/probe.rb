# frozen_string_literal: true

# The pills and the tiles are Poetry's accordion items, each a glass host
# whose glass draws (marked ready, its canvas the item's first child and
# holding pixels). A click on a pill opens it into its card: aria-expanded,
# the content shown, focus in the card, the step and close buttons shown.
# Next and Previous step from card to card without closing one and keep
# focus; at the first item Previous is aria-disabled and does nothing.
# Escape closes the card and focus returns to its pill; so does Close. The
# keyboard opens a pill too. A tile opens and the open one closes; pressed
# again, it closes. With motion on, a pill grows frame by frame from its
# label to its card, cut to its size, and gives its size back to CSS at
# rest; a tile springs past its height and settles 10 px apart. With motion
# reduced, both take their size at once.
pills = "#glass-pillars"
tiles = "#glass-questions"
pill = ->(value) { %(#{pills} [data-liquid-glass-accordion-item="#{value}"]) }
tile = ->(value) { %(#{tiles} [data-liquid-glass-accordion-item="#{value}"]) }
trigger = ->(item) { %(#{item} > [data-slot="accordion-header"] > [data-slot="accordion-trigger"]) }
panel = ->(item) { %(#{item} > [data-slot="accordion-content"]) }
control = ->(kind) { %(#{pills} [data-liquid-glass-accordion-control="#{kind}"]) }
find = ->(selector) { %{document.querySelector(#{selector.to_json})} }

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.03
  end
  true
end
expanded = ->(item) { attr(trigger.call(item), "aria-expanded") == "true" }
open_values = lambda do |root|
  js(%{Array.from(document.querySelectorAll(#{"#{root} [data-liquid-glass-accordion-item][data-open]".to_json})).map((el) => el.dataset.liquidGlassAccordionItem)})
end
focused = ->(selector) { js(%{document.activeElement === #{find.call(selector)}}) }
# How many of a host's canvas pixels are not transparent.
drawn = lambda do |item|
  js(<<~JS)
    (() => {
      const canvas = #{find.call(item)}.firstElementChild;
      if (!canvas || canvas.tagName !== "CANVAS" || !canvas.width) return 0;
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let count = 0;
      for (let index = 3; index < data.length; index += 4) if (data[index] > 0) count++;
      return count;
    })()
  JS
end

expect("five pills and four tiles, each Poetry's accordion item and a glass host") do
  count(%(#{pills} [data-slot="accordion-item"][data-liquid-glass-host])) == 5 &&
    count(%(#{tiles} [data-slot="accordion-item"][data-liquid-glass-host])) == 4
end
expect("the pills stand in a named list, each a list item with its label in an h3") do
  attr(%(#{pills} > [data-slot="accordion"]), "role") == "list" &&
    attr(%(#{pills} > [data-slot="accordion"]), "aria-label") == "The five pillars of Islam" &&
    count(%(#{pills} [role="listitem"] > h3 > button[aria-controls])) == 5
end
[ [ pill.call("salah"), "a pill" ], [ tile.call("hours"), "the open tile" ] ].each do |item, what|
  expect("#{what} draws its glass: marked ready, its canvas the item's first child, holding pixels") do
    within.call(10) { js(%{#{find.call(item)}.hasAttribute("data-liquid-glass-ready")}) } && within.call(3) { drawn.call(item) > 500 }
  end
end
note("a pill's canvas pixels", drawn.call(pill.call("salah")))
expect("at rest nothing is open among the pills, and the step and close buttons are hidden and inert") do
  open_values.call(pills).empty? &&
    js(%{Array.from(document.querySelectorAll('#{pills} [data-liquid-glass-accordion-control]')).every((button) => button.inert && !button.closest('[data-slot="liquid-glass-accordion-control"]').hasAttribute("data-shown"))})
end
expect("the first tile is open, its answer shown") do
  expanded.call(tile.call("hours")) && visible?(panel.call(tile.call("hours")))
end

click trigger.call(pill.call("salah"))
expect("a click on a pill opens it: aria-expanded, its content shown") do
  within.call(2) { expanded.call(pill.call("salah")) && visible?(panel.call(pill.call("salah"))) } &&
    text(panel.call(pill.call("salah"))).start_with?("Salah. Five prayers a day")
end
expect("focus moves into the card") { within.call(1) { focused.call(panel.call(pill.call("salah"))) } }
expect("its label is gone while the card is open") do
  within.call(1) { js(%{getComputedStyle(#{find.call(trigger.call(pill.call("salah")))}).visibility}) == "hidden" }
end
expect("the step and close buttons show and can be reached") do
  within.call(1) do
    js(%{Array.from(document.querySelectorAll('#{pills} [data-liquid-glass-accordion-control]')).every((button) => !button.inert && button.closest('[data-slot="liquid-glass-accordion-control"]').hasAttribute("data-shown"))})
  end
end

click control.call("next")
expect("Next opens the item below without closing the card: Zakat is open, Salah closed") do
  within.call(2) { open_values.call(pills) == %w[zakat] && visible?(panel.call(pill.call("zakat"))) }
end
expect("Next keeps focus, so pressing it again keeps stepping") { focused.call(control.call("next")) }
click control.call("previous")
click control.call("previous")
expect("Previous twice steps back up to Shahada") { within.call(2) { open_values.call(pills) == %w[shahada] } }
expect("at the first item Previous is aria-disabled, still focusable") do
  within.call(1) { attr(control.call("previous"), "aria-disabled") == "true" } && focused.call(control.call("previous"))
end
click control.call("previous")
expect("and pressed there it does nothing") { open_values.call(pills) == %w[shahada] }

focus panel.call(pill.call("shahada"))
press "Escape"
expect("Escape closes the card") { within.call(2) { open_values.call(pills).empty? } }
expect("and focus returns to its pill") { within.call(1) { focused.call(trigger.call(pill.call("shahada"))) } }
expect("the buttons hide again") do
  within.call(1) { js(%{document.querySelector('#{control.call("close")}').inert}) }
end

press "ArrowDown"
expect("the arrow keys move between the pills' labels") { within.call(1) { focused.call(trigger.call(pill.call("salah"))) } }
press "Enter"
expect("Enter opens the focused pill") { within.call(2) { open_values.call(pills) == %w[salah] } }
click control.call("close")
expect("Close closes the card, and focus returns to its pill") do
  within.call(2) { open_values.call(pills).empty? } && within.call(1) { focused.call(trigger.call(pill.call("salah"))) }
end

click trigger.call(tile.call("excused"))
expect("a tile opens, and the open one closes") do
  within.call(2) { open_values.call(tiles) == %w[excused] && visible?(panel.call(tile.call("excused"))) }
end
expect("the open tile stands 10 px apart with all four corners round") do
  within.call(2) do
    js(%{(() => { const style = getComputedStyle(#{find.call(tile.call("excused"))}); return style.marginTop === "10px" && style.borderBottomLeftRadius === "18px" && style.borderTopRightRadius === "18px"; })()})
  end
end
click trigger.call(tile.call("excused"))
expect("pressed again, the tile closes") { within.call(2) { open_values.call(tiles).empty? } }

# With motion on: a pill grows frame by frame, a tile springs. Every write of the
# host's or the panel's style is recorded in the page. (A headless browser draws the
# glass a few frames a second here and the engine steps at most 1/30 s a frame, so
# the motion takes seconds: the deadlines are long.)
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
hajj = pill.call("hajj")
label = js(%{#{find.call(hajj)}.offsetWidth})
js(<<~JS)
  (() => {
    const host = #{find.call(hajj)};
    window.pillWrites = [];
    new MutationObserver(() => window.pillWrites.push([host.style.width, host.style.getPropertyValue("--liquid-glass-accordion-clip")]))
      .observe(host, { attributes: true, attributeFilter: ["style"] });
    #{find.call(trigger.call(hajj))}.click();
    return true;
  })()
JS
rest = -> { js(%{#{find.call(hajj)}.style.width}) == "" && js("window.pillWrites.length") > 2 }
settled = within.call(20) { rest.call }
writes = js("window.pillWrites")
grown = writes.map { _1.first.to_f }.reject(&:zero?)
card = js(%{#{find.call(panel.call(hajj))}.offsetWidth})
note("a pill's width as it grows, every write (px)", grown.each_slice([ grown.size / 8, 1 ].max).map { _1.first.round })
expect("with motion on, a pill grows frame by frame from its label to its card, cut to its size") do
  settled && grown.size >= 3 && grown.first < grown.last && grown.first >= label - 1 && (grown.last - card).abs < 8 &&
    grown.each_cons(2).all? { |a, b| b >= a - 0.01 } && writes.any? { _1.last.to_s.start_with?("inset(") }
end
expect("at rest it gives its size back to CSS and is as wide as its card") do
  js(%{#{find.call(hajj)}.offsetWidth}) == card && js(%{#{find.call(hajj)}.style.getPropertyValue("--liquid-glass-accordion-clip")}) == ""
end
js(%{void #{find.call(trigger.call(pill.call("shahada")))}.click()})
expect("pressing another pill closes the open one as it opens") { within.call(2) { open_values.call(pills) == %w[shahada] } }
expect("and both reach their size") do
  within.call(20) { js(%{#{find.call(hajj)}.style.width}) == "" && js(%{#{find.call(pill.call("shahada"))}.style.width}) == "" }
end

fitr = tile.call("fitr")
js(<<~JS)
  (() => {
    const panel = #{find.call(panel.call(fitr))};
    window.tileHeights = [];
    new MutationObserver(() => window.tileHeights.push(parseFloat(panel.style.height) || 0))
      .observe(panel, { attributes: true, attributeFilter: ["style"] });
    #{find.call(trigger.call(fitr))}.click();
    return true;
  })()
JS
sprung = within.call(20) { js("window.tileHeights.length") > 2 && js(%{#{find.call(panel.call(fitr))}.style.height}) == "" }
heights = js("window.tileHeights")
content = js(%{#{find.call(panel.call(fitr))}.firstElementChild.offsetHeight})
note("a tile's height peak and its content's height (px)", [ heights.max.to_f.round(1), content ])
expect("with motion on, a tile's height springs a little past its content's, and settles") do
  sprung && heights.max.to_f > content + 2
end
expect("settled, it stands 10 px apart") { js(%{getComputedStyle(#{find.call(fitr)}).marginTop}) == "10px" }
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])

js(%{void #{find.call(trigger.call(pill.call("zakat")))}.click()})
expect("with motion reduced, a pill takes its card's size at once") do
  within.call(1) { open_values.call(pills) == %w[zakat] } && js(%{#{find.call(pill.call("zakat"))}.style.width}) == "" &&
    js(%{#{find.call(pill.call("zakat"))}.offsetWidth}) == js(%{#{find.call(panel.call(pill.call("zakat")))}.offsetWidth})
end

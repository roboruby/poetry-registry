# frozen_string_literal: true

# The rail has one card. It opens beside the tick under the pointer, stays
# open while the pointer or keyboard focus moves along the ticks and stands
# beside each in turn with that turn's words, closes when they leave, and
# is still one card after a morph of the rail lands while it is open.
tick = '[data-slot="assistant-ui-elements-conversation-map-tick"]'
panel = '[data-slot="hover-card-content"]'
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# The cards in the document, the open ones, and the open one against the
# tick at +index+ (0 to 7 on the first rail, 8 to 10 on the second).
look = lambda do |index|
  js(<<~JS)
    (() => {
      const tick = document.querySelectorAll('#{tick}')[#{index}]
      const panels = Array.from(document.querySelectorAll('#{panel}'))
      const open = panels.filter((panel) => panel.hasAttribute("data-open") && !panel.hidden)
      if (open.length !== 1) return { open: open.length, panels: panels.length }
      const at = tick.getBoundingClientRect()
      const box = open[0].getBoundingClientRect()
      const title = open[0].querySelector('[data-slot$="card-title"]').textContent
      const preview = open[0].querySelector('[data-slot$="card-preview"]').textContent
      return {
        open: 1, panels: panels.length, kept: open[0] === window.conversationMapCard, title,
        words: title === tick.getAttribute("aria-label") && preview === tick.dataset.preview,
        level: Math.abs((box.top + box.height / 2) - (at.top + at.height / 2)),
        left_of: at.left - box.right, right_of: box.left - at.right
      }
    })()
  JS
end
beside = ->(at, gap) { at["open"] == 1 && at["words"] && at["level"] < 1.5 && (at[gap] - 10).abs < 1.5 }
events = -> { js("[window.conversationMapOpened, window.conversationMapClosed]") }

js(<<~JS)
  (() => {
    window.conversationMapOpened = 0
    window.conversationMapClosed = 0
    document.addEventListener("poetry:hover-card:open", () => { window.conversationMapOpened += 1 })
    document.addEventListener("poetry:hover-card:closed", () => { window.conversationMapClosed += 1 })
    document.addEventListener("community--assistant-ui-elements-conversation-map:select", (event) => { window.conversationMapPicked = event.detail.id })
    // The first rail as a later render would send it, the sixth turn active.
    const rail = document.querySelector('[data-slot="assistant-ui-elements-conversation-map"]')
    rail.id = "conversation-map-probe"
    const next = rail.cloneNode(true)
    const ticks = Array.from(next.querySelectorAll('#{tick}'))
    const [was, now] = [ticks[3], ticks[5]]
    const bars = [was.firstElementChild.className, now.firstElementChild.className]
    was.firstElementChild.className = bars[1]
    now.firstElementChild.className = bars[0]
    was.removeAttribute("data-active")
    was.removeAttribute("aria-current")
    now.setAttribute("data-active", "")
    now.setAttribute("data-in-view", "")
    now.setAttribute("aria-current", "true")
    window.conversationMapNext = next.outerHTML
  })()
JS

expect("each rail holds one card, closed") { look.call(0) == { "open" => 0, "panels" => 2 } }

# The pointer along three ticks.
hover tick, nth: 2
expect("resting on the third tick opens the card beside it, 10px to its left, with that turn's words") do
  soon.call { beside.call(look.call(2), "left_of") } && look.call(2)["title"] == "Ranking results by relevance"
end
js(%((() => { window.conversationMapCard = document.querySelector('#{panel}[data-open]') })()))
hover tick, nth: 3
expect("on the fourth tick the same card stands beside it with the fourth turn's words") do
  at = look.call(3)
  at["kept"] && beside.call(at, "left_of") && at["title"] == "Highlighting the matched words"
end
hover tick, nth: 4
expect("and on the fifth, one card in the rail still") do
  at = look.call(4)
  at["kept"] && at["panels"] == 2 && beside.call(at, "left_of") && at["title"] == "Typo tolerance with trigrams"
end
expect("the card opened once and never closed between the ticks") { events.call == [ 1, 0 ] }

click tick, nth: 4
expect("a click dispatches select with the turn's id") { js("window.conversationMapPicked") == "c5" }
expect("and leaves the card up under the pointer") { look.call(4)["kept"] && events.call == [ 1, 0 ] }

hover "p"
expect("leaving the rail closes the card") { soon.call { look.call(0)["open"].zero? } }
expect("and the card is back in its rail") do
  soon.call { js(%(document.querySelector('#{tick}').closest('[data-slot="hover-card"]').contains(window.conversationMapCard))) }
end

# Keyboard focus along the ticks.
js("document.activeElement.blur()")
focus '[role="region"]'
press "Tab"
expect("Tab reaches the rail's one stop, the tick last focused") { active.include?("Typo tolerance with trigrams") }
expect("keyboard focus opens the card beside the focused tick") { soon.call { beside.call(look.call(4), "left_of") } }
press "ArrowDown"
expect("ArrowDown moves focus to the sixth tick and the card with it") do
  at = look.call(5)
  active.include?("Paginating search results") && at["kept"] && beside.call(at, "left_of")
end
press "End"
expect("End takes both to the last tick") { beside.call(look.call(7), "left_of") && look.call(7)["title"] == "When to move to a search engine" }
press "Home"
expect("Home takes both to the first") { beside.call(look.call(0), "left_of") && look.call(0)["title"] == "How do I add full-text search to a Rails app?" }
expect("the card stayed open through the arrows") { events.call == [ 2, 1 ] }
press "Escape"
expect("Escape closes the card and focus stays on the tick") do
  soon.call { look.call(0)["open"].zero? } && active.include?("How do I add full-text search")
end
press "ArrowDown"
expect("the next tick opens it again") { soon.call { beside.call(look.call(1), "left_of") } }
press "Tab"
expect("Tab moves on to the short thread's rail: the first card closes and the second opens on the right of its tick") do
  soon.call { beside.call(look.call(8), "right_of") }
end
js("document.activeElement.blur()")
expect("focus that leaves the ticks closes the card") { soon.call { look.call(0)["open"].zero? } }

# A morph of the rail while its card is open under the pointer.
hover tick, nth: 1
expect("the card is open on the second tick") { soon.call { beside.call(look.call(1), "left_of") } }
js(<<~JS)
  (() => {
    const stream = document.createElement("turbo-stream")
    stream.setAttribute("action", "replace")
    stream.setAttribute("method", "morph")
    stream.setAttribute("target", "conversation-map-probe")
    const template = document.createElement("template")
    template.innerHTML = window.conversationMapNext
    stream.append(template)
    document.body.append(stream)
  })()
JS
expect("the morph lands: the sixth turn is the active one") do
  soon.call { attr("#conversation-map-probe #{tick}[data-active]", "data-entry-id") == "c6" }
end
expect("one card is open beside the second tick afterwards, and no other is left on the page") do
  soon.call { (at = look.call(1)) && at["panels"] == 2 && beside.call(at, "left_of") }
end
hover tick, nth: 2
expect("and it still follows the pointer to the next tick") { beside.call(look.call(2), "left_of") }
hover "p"
expect("and closes when the pointer leaves") { soon.call { look.call(0) == { "open" => 0, "panels" => 2 } } }

# A rail copied while its card is open holds no card of its own (the open
# one is portaled out of it), and the popper places the hover card's root
# in its stead: the ticks stay where they were all the same.
places = lambda do
  js(<<~JS)
    (() => {
      const rail = document.querySelector("#conversation-map-probe").getBoundingClientRect()
      return Array.from(document.querySelectorAll('#conversation-map-probe #{tick}')).map((tick) => {
        const box = tick.getBoundingClientRect()
        return Math.round(box.left - rail.left) + ":" + Math.round(box.top - rail.top)
      })
    })()
  JS
end
hover tick, nth: 1
expect("the card is open again") { soon.call { look.call(1)["open"] == 1 } }
before = places.call
js(%((() => { const rail = document.querySelector("#conversation-map-probe"); rail.replaceWith(rail.cloneNode(true)) })()))
wait 0.5
hover tick, nth: 2
hover tick, nth: 3
expect("the copy's ticks keep their places, under the pointer too") { places.call == before }

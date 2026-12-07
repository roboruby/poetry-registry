# frozen_string_literal: true

# The rail follows the thread it sits beside: first the demo's own
# scroller, then the same thread scrolling the page itself. A tick's click
# scrolls whichever one it is to that turn.
active = -> { attr('[data-slot="assistant-ui-elements-conversation-map-tick"][data-active]', "data-entry-id") }
tick = ->(id) { %([data-slot="assistant-ui-elements-conversation-map-tick"][data-entry-id="#{id}"]) }
scroller = <<~JS
  (() => {
    let node = document.getElementById("message_u1").parentElement
    while (node && !["auto", "scroll"].includes(getComputedStyle(node).overflowY)) node = node.parentElement
    return node
  })()
JS

expect("the first turn is active at rest") { active.call == "u1" }
js(%((() => { const viewport = #{scroller}; const turn = document.getElementById("message_u2");
  viewport.scrollTop += turn.getBoundingClientRect().top - viewport.getBoundingClientRect().top })()))
wait 0.3
expect("scrolling the thread to the second turn makes it active") { active.call == "u2" }

js(%(document.addEventListener("community--assistant-ui-conversation-map:select", (event) => { window.picked = event.detail.id })))
click tick.call("u5")
wait 0.3
expect("a tick's click dispatches select with its turn") { js("window.picked") == "u5" }
expect("and scrolls the thread there") do
  js(%((() => { const viewport = #{scroller}; return Math.abs(document.getElementById("message_u5").getBoundingClientRect().top - viewport.getBoundingClientRect().top) < 2 })()))
end
expect("which makes that turn active") { active.call == "u5" }

# The same thread laid out in the page: nothing above the messages scrolls,
# the page runs on below the demo, and the map arrives again as a Turbo
# Stream replace would bring it, so it looks for its viewport anew.
js(<<~JS)
  (() => {
    for (let node = document.getElementById("message_u1").parentElement; node && node.id !== "demo"; node = node.parentElement) {
      node.style.overflow = "visible"
      node.style.height = "auto"
      node.style.maxHeight = "none"
    }
    const below = document.createElement("div")
    below.style.height = "2000px"
    document.body.append(below)
    const map = document.querySelector('[data-slot="assistant-ui-conversation-map"]')
    map.replaceWith(map.cloneNode(true))
    window.scrollTo(0, 0)
  })()
JS
wait 0.3
expect("the thread no longer scrolls on its own") { js(scroller).nil? }
js(%(void window.scrollTo(0, document.getElementById("message_u3").getBoundingClientRect().top + scrollY)))
wait 0.3
expect("scrolling the page to the third turn makes it active") { active.call == "u3" }
js(%(void window.scrollTo(0, document.getElementById("message_u6").getBoundingClientRect().top + scrollY)))
wait 0.3
expect("and the sixth turn when the page reaches it") { active.call == "u6" }

click tick.call("u4")
wait 0.3
expect("a tick's click scrolls the page to its turn") { js(%(Math.abs(document.getElementById("message_u4").getBoundingClientRect().top) < 2)) }
expect("which makes that turn active") { active.call == "u4" }

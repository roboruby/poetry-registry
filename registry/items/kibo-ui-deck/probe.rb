# frozen_string_literal: true

# The controlled deck, driven as a person would: a short drag springs home
# and keeps the card; a drag past the threshold swipes it right and says so;
# while it is held the card follows at 0.35 of the pointer, grown and
# tilted; the page's Next buttons move it with no event; ArrowLeft on the
# focused deck swipes left; after the last card the empty state shows and
# the buttons are disabled; an index written from a script brings the cards
# back. Every state that follows an event is polled until it holds.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

deck = "#kibo-ui-deck-controlled"
card = %(#{deck} [data-slot="kibo-ui-deck-card"][data-top])
top = -> { js(%((() => document.querySelector('#{card} h3')?.textContent.trim() ?? null)())) }
shown = ->(what) { text(%([data-kibo-ui-deck-for="kibo-ui-deck-controlled"][data-kibo-ui-deck-show="#{what}"])) }
events = -> { js("window.kiboDeckEvents") }
left_button = %([data-kibo-ui-deck-for="kibo-ui-deck-controlled"][data-kibo-ui-deck-direction="left"])
right_button = %([data-kibo-ui-deck-for="kibo-ui-deck-controlled"][data-kibo-ui-deck-direction="right"])
# The top card's centre, in the window, once the deck is in the middle of it.
centre = lambda do
  js(%((() => { document.querySelector('#{deck}').scrollIntoView({ block: "center" }); return true; })()))
  sleep 0.3
  js(%((() => { const box = document.querySelector('#{card}').getBoundingClientRect(); return [box.left + box.width / 2, box.top + box.height / 2]; })()))
end
# Presses the top card and moves the pointer by the steps, holding it there.
drag = lambda do |steps|
  x, y = centre.call
  @page.mouse.move(x: x, y: y)
  @page.mouse.down
  steps.each do |step|
    @page.mouse.move(x: x + step, y: y)
    sleep 0.02
  end
  [ x, y ]
end
pose = -> { js(%((() => { const style = getComputedStyle(document.querySelector('#{card}')); return [style.translate, style.rotate, style.scale]; })())) }

js(%((() => { window.kiboDeckEvents = []; for (const name of ["swipe", "change"]) document.addEventListener(`community--kibo-ui-deck:${name}`, (event) => window.kiboDeckEvents.push([name, event.target.id, event.detail.index, event.detail.direction ?? null])); return true; })()))

expect("Card 1 is on top from the server") { top.call == "Card 1" }
expect("three cards show, the rest wait hidden") { count(%(#{deck} [data-slot="kibo-ui-deck-card"]:not([hidden]))) == 3 }
expect("the card beneath is smaller and lower") do
  js(%((() => { const style = getComputedStyle(document.querySelector('#{deck} [data-slot="kibo-ui-deck-card"][data-depth="1"]')); return [style.scale, style.translate]; })())) == [ "0.95", "0px 4px" ]
end
expect("the index line reads 0 and left") { shown.call("index") == "0" && shown.call("direction") == "left" }
expect("the deck is a named group the keyboard reaches") do
  attr(deck, "role") == "group" && attr(deck, "aria-label") == "Coloured cards" && attr(deck, "tabindex") == "0"
end

drag.call([ 20, 40, 60, 80, 100 ])
expect("held 100px over, the card follows at 35px, tilted 4.375deg and grown to 1.05") do
  soon.call { pose.call == [ "35px", "4.375deg", "1.05" ] }
end
@page.mouse.up
expect("let go short of the threshold, it springs home and stays on top") do
  soon.call { top.call == "Card 1" && pose.call == [ "0px", "0deg", "1" ] }
end
expect("and nothing is dispatched") { events.call.empty? }

drag.call([ 40, 80, 120, 160, 200 ])
@page.mouse.up
expect("dragged 200px right, Card 2 comes on top") { soon.call { top.call == "Card 2" } }
expect("swipe said index 0, right, and change said index 1") do
  soon.call { events.call == [ [ "swipe", "kibo-ui-deck-controlled", 0, "right" ], [ "change", "kibo-ui-deck-controlled", 1, nil ] ] }
end
expect("the index line follows to 1") { soon.call { shown.call("index") == "1" } }
expect("Card 1 is gone") { js(%(document.querySelectorAll('#{deck} [data-slot="kibo-ui-deck-card"]')[0].hidden)) == true }

click right_button
expect("Next (Right Animation) puts Card 3 on top") { soon.call { top.call == "Card 3" } }
expect("the line reads 2 and right") { soon.call { shown.call("index") == "2" && shown.call("direction") == "right" } }
expect("and the button dispatches nothing, as a controlled index does") { events.call.length == 2 }

focus deck
press "ArrowLeft"
expect("ArrowLeft on the focused deck swipes Card 3 away to the left") { soon.call { top.call == "Card 4" } }
expect("swipe said index 2, left, and change index 3") do
  soon.call { events.call[2..] == [ [ "swipe", "kibo-ui-deck-controlled", 2, "left" ], [ "change", "kibo-ui-deck-controlled", 3, nil ] ] }
end

click left_button
expect("Next (Left Animation) puts Card 5 on top, the line at 4 and left") do
  soon.call { top.call == "Card 5" && shown.call("index") == "4" && shown.call("direction") == "left" }
end
expect("the empty state waits hidden from assistive technology") { attr(%(#{deck} [data-slot="kibo-ui-deck-empty"]), "aria-hidden") == "true" }

click left_button
expect("after the last card the deck is empty") { soon.call { attr(deck, "data-empty") == "" && top.call.nil? } }
expect("and No more cards shows") { soon.call { visible?(%(#{deck} [data-slot="kibo-ui-deck-empty"])) && text(%(#{deck} [data-slot="kibo-ui-deck-empty"])) == "No more cards" } }
expect("its box is no longer hidden from assistive technology") { attr(%(#{deck} [data-slot="kibo-ui-deck-empty"]), "aria-hidden").nil? }
expect("both Next buttons are disabled") { soon.call { attr(left_button, "disabled") && attr(right_button, "disabled") } }

js(%((() => { document.querySelector('#{deck}').setAttribute("data-community--kibo-ui-deck-index-value", "0"); return true; })()))
expect("an index written from a script brings Card 1 back on top") { soon.call { top.call == "Card 1" && attr(deck, "data-empty").nil? } }
expect("and enables the buttons, the line back at 0") do
  soon.call { attr(left_button, "disabled").nil? && shown.call("index") == "0" }
end
expect("still with no event") { events.call.length == 4 }

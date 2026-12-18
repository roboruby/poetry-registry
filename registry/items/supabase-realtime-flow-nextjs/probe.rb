# frozen_string_literal: true

# The demo, with no grant: the original's canvas mounts over the server's
# diagram, a dragged node moves and the change event tells the host the
# diagram in the flat shape, and a Turbo morph keeps what was moved. Then
# the pilot host's together page, one fresh document opened in two
# browsers at once: both seed it and it holds one diagram, nodes dragged
# in both at the same moment converge, a deletion reaches the other, and a
# reload rebuilds the diagram from the database, the server's shell too.
root = '[data-slot="supabase-realtime-flow-nextjs"] [data-island-root]'
state = ->(page) { page.evaluate("document.querySelector('#{root}')?.dataset.state") }
settled = ->(page, wanted) { 40.times.any? { state.call(page) == wanted || (sleep(0.5) && false) } }
node = ->(id) { %(#{root} .react-flow__node[data-id="#{id}"]) }
place = ->(page, id) { page.evaluate("document.querySelector('#{node.call(id)}')?.style.transform") }
places = ->(page) { page.evaluate("Array.from(document.querySelectorAll('#{root} .react-flow__node')).map((node) => `${node.dataset.id} ${node.style.transform}`).sort().join(', ')") }
# Positions by node id, from "id translate(Xpx, Ypx)" lists, and whether two agree to a hundredth.
coords = ->(list) { list.to_s.scan(/(\S+) translate\(([-\d.e]+)px, ([-\d.e]+)px\)/).to_h { [ _1, [ _2.to_f, _3.to_f ] ] } }
close = ->(a, b) { a.keys.sort == b.keys.sort && a.all? { |id, (x, y)| (x - b[id][0]).abs < 0.01 && (y - b[id][1]).abs < 0.01 } }
drag = lambda do |page, id, dx, dy|
  x, y = page.evaluate("((box) => [box.x + box.width / 2, box.y + box.height / 2])(document.querySelector('#{node.call(id)}').getBoundingClientRect())")
  page.mouse.move(x: x, y: y)
  page.mouse.down
  page.mouse.move(x: x + dx, y: y + dy, steps: 8)
  page.mouse.up
end

expect("the canvas mounts over the server's diagram") { settled.call(@page, "ready") && count("#{root} .react-flow__node") == 5 && count("#{root} .react-flow__edge") == 5 }
expect("the shell steps aside") { !visible?('[data-slot="supabase-realtime-flow-nextjs-pane"]') }
expect("with the edge's label and the controls") { text("#{root} .react-flow__edge-text") == "approved" && count("#{root} .react-flow__controls-button") >= 3 }
js("(() => { window.probeChanges = []; document.addEventListener('community--supabase-realtime-flow-nextjs:change', (event) => window.probeChanges.push(event.detail)); return true })()")
before = place.call(@page, "tests")
drag.call(@page, "tests", 60, 40)
wait 0.5
moved = place.call(@page, "tests")
expect("a dragged node moves") { moved != before }
expect("and the host is told the diagram once, in the flat shape") do
  changes = js("window.probeChanges")
  last = changes.last || {}
  tests = Array(last["nodes"]).find { _1["id"] == "tests" } || {}
  changes.size == 1 && last["nodes"].size == 5 && last["edges"].size == 5 &&
    close.call(coords.call("tests #{moved}"), { "tests" => [ tests["x"].to_f, tests["y"].to_f ] })
end
js(<<~JS)
  (async () => {
    const html = await (await fetch(location.href)).text()
    Turbo.morphElements(document.getElementById("demo"), new DOMParser().parseFromString(html, "text/html").getElementById("demo"))
    return true
  })()
JS
wait 1
expect("a morph keeps the moved node") { place.call(@page, "tests") == moved && count("#{root} .react-flow__node") == 5 }
expect("no connection was opened") { js("performance.getEntriesByType('resource').some((entry) => /yrby|actioncable|cable/.test(entry.name))") == false }

# Two browsers on one document, opened at once: each seeds the empty document.
origin = js("location.origin")
key = "probe-#{Process.clock_gettime(Process::CLOCK_REALTIME, :millisecond)}"
url = "#{origin}/items/supabase-realtime-flow-nextjs/together?document=#{key}"
other_browser = Pilot.browser
other, other_problems = Pilot.page(other_browser)
[ Thread.new { Pilot.visit(@page, url) }, Thread.new { Pilot.visit(other, url) } ].each(&:join)
expect("both browsers sync the document") { settled.call(@page, "synced") && settled.call(other, "synced") }
wait 0.5
expect("and hold one diagram, not two seeds") do
  count("#{root} .react-flow__node") == 5 && count("#{root} .react-flow__edge") == 5 && places.call(@page) == places.call(other)
end

[ Thread.new { drag.call(@page, "tests", -50, 30) }, Thread.new { drag.call(other, "preview", 70, 40) } ].each(&:join)
wait 1
mine = places.call(@page)
expect("nodes dragged in both at the same moment converge") do
  mine == places.call(other) && place.call(@page, "tests") != "translate(0px, 110px)" && place.call(@page, "preview") != "translate(300px, 110px)"
end
expect("a selection stays with the browser that made it") do
  js("document.querySelector('#{node.call("tests")}').classList.contains('selected')") &&
    !other.evaluate("document.querySelector('#{node.call("tests")}').classList.contains('selected')")
end

x, y = other.evaluate("((box) => [box.x + box.width / 2, box.y + box.height / 2])(document.querySelector('#{root} .react-flow__edge[data-id=\"tests-review\"] .react-flow__edge-interaction').getBoundingClientRect())")
other.mouse.click(x: x, y: y)
sleep 0.3
other.keyboard.type(:Backspace)
wait 1
expect("an edge deleted in one is gone in the other") do
  count("#{root} .react-flow__edge") == 4 && other.evaluate("document.querySelectorAll('#{root} .react-flow__edge').length") == 4 &&
    count("#{root} .react-flow__node") == 5
end

Pilot.visit(@page, url)
shell = js("Array.from(document.querySelectorAll('[data-slot=\"island-shell\"] [data-slot=\"supabase-realtime-flow-nextjs-node\"]')).map((node) => `${node.dataset.id} translate(${node.style.left}, ${node.style.top})`).sort().join(', ')")
expect("the server renders the saved diagram as the shell") { close.call(coords.call(shell), coords.call(mine)) }
settled.call(@page, "synced")
wait 0.5
expect("and the canvas syncs it back") { places.call(@page) == mine && count("#{root} .react-flow__edge") == 4 }
expect("the second browser logged no problem") { other_problems.empty? }
note("the second browser's problems", other_problems) if other_problems.any?
other.close

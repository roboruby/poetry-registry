# frozen_string_literal: true

# Three columns open on their first logos, named. With motion on, a little
# past two seconds every column shows its second logo, the last column
# having changed first. Under reduced motion nothing changes after the
# interval. Every change is waited for with a deadline.
board = '[data-slot="cult-ui-logo-carousel"]'
columns = %(#{board} [data-slot="cult-ui-logo-carousel-column"])
now = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }
# What each column shows, by the name of its visible logo.
shown = lambda do
  js(%(Array.from(document.querySelectorAll('#{columns}')).map((column) => {
    const logo = Array.from(column.children).find((item) => !item.hidden)
    return logo ? logo.querySelector('svg').getAttribute('aria-label') : null
  }).join(',')))
end
motion = js(%(document.documentElement.dataset.motion || (matchMedia("(prefers-reduced-motion: reduce)").matches ? "reduce" : "full")))

expect("three columns render") { count(columns) == 3 }
expect("the first logos are Apple, Supabase and Vercel") { shown.call == "Apple,Supabase,Vercel" }
expect("each logo is an image named for its brand") do
  js(%(Array.from(document.querySelectorAll('#{columns} svg')).every((svg) => svg.getAttribute("role") === "img" && svg.getAttribute("aria-label"))))
end
expect("a column is not a live region") { js(%(!document.querySelector('#{board} [aria-live]'))) }
expect("the columns are 96 px tall and 192 px wide on a wide screen") do
  js(%(Array.from(document.querySelectorAll('#{columns}')).every((column) => column.offsetHeight === 96 && column.offsetWidth === 192)))
end

if motion == "reduce"
  wait 2.8
  expect("under reduced motion the columns hold their first logos") { shown.call == "Apple,Supabase,Vercel" }
else
  js(%((() => {
    window.__logoSeen = []
    const seen = window.__logoSeen
    const names = () => Array.from(document.querySelectorAll('#{columns}')).map((column) => {
      const logo = Array.from(column.children).find((item) => !item.hidden)
      return logo ? logo.querySelector('svg').getAttribute('aria-label') : null
    })
    let before = names()
    const watch = new MutationObserver(() => {
      const after = names()
      after.forEach((name, place) => { if (name && name !== before[place]) seen.push(place) })
      before = after
    })
    watch.observe(document.querySelector('#{board}'), { subtree: true, attributes: true, attributeFilter: ["hidden"] })
  })()))
  deadline = now.call + 4
  sleep 0.05 until shown.call == "Lowes,Ally,Pierre" || now.call > deadline
  expect("a little past two seconds every column shows its second logo") { shown.call == "Lowes,Ally,Pierre" }
  expect("the last column changed first, the first column last") { js(%(window.__logoSeen.join(","))) == "2,1,0" }
end

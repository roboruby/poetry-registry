# frozen_string_literal: true

# The server writes dates in UTC; the controller writes them again in the
# viewer's time zone and locale, as the original's Intl formatting does. A
# table without relative_to: counts relative dates from the viewer's clock
# and writes them again as they age: every second while the freshest is
# under a minute old.
table = '[data-slot="assistant-ui-elements-data-table"]'
date = '[data-slot="assistant-ui-elements-data-table-date"]'
started = %(document.querySelectorAll('#{table}')[1].querySelector('#{date}[data-date-style="datetime"]'))
viewer = %(new Intl.DateTimeFormat("en-US", { dateStyle: "medium", timeStyle: "short" }).format(new Date(#{started}.dataset.date)))

note "the viewer's time zone", js("Intl.DateTimeFormat().resolvedOptions().timeZone")
expect("a date-time reads in the viewer's time zone") { js(%(#{started}.textContent === #{viewer})) }
js(%(void (#{started}.textContent = "stale")))
js(%(void #{started}.closest('#{table}').dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }))))
expect("and is written again after a morph") { js(%(#{started}.textContent === #{viewer})) }
expect("its title is the ISO instant") { js(%(#{started}.title === new Date(#{started}.dataset.date).toISOString())) }

fixed = %(document.querySelector('#{table}').querySelector('#{date}[data-date-style="relative"]'))
expect("with relative_to: a relative date counts from that time") { js(%(#{fixed}.textContent)) == "2 hours ago" }

js(<<~JS)
  (() => {
    const first = document.querySelector('#{table}')
    const ran = #{fixed}.dataset.date
    first.querySelectorAll('#{date}[data-date-style="relative"]').forEach((cell) => {
      if (cell.dataset.date === ran) cell.dataset.date = new Date(Date.now() - 5000).toISOString()
    })
    first.removeAttribute("data-community--assistant-ui-elements-data-table-relative-to-value")
  })()
JS
wait 0.3
seconds = -> { js(%(#{fixed}.textContent))[/\A(\d+) seconds ago\z/, 1].to_i }
first = seconds.call
expect("without it, a date 5 seconds old reads so from the viewer's clock") { first.between?(5, 6) }
wait 2.5
expect("and ticks on each second without a render") { seconds.call.between?(first + 2, first + 4) }

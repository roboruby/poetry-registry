# Hovering the primary button opens the icon cell's padding to 8px a side
# (motion on), and leaving closes it. Each check polls with a deadline.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
js(%{document.head.insertAdjacentHTML("beforeend", '<meta name="turbo-prefetch" content="false">')})
btn = '[data-slot="cult-ui-organic-button"]'
pad = %(parseFloat(getComputedStyle(document.querySelector('#{btn} [data-slot="cult-ui-organic-button-icon"] > span')).paddingLeft))
expect("the button is a link to the demo's id") { attr(btn, "href") == "#shape-button-section" }
expect("at rest the icon cell has no padding") { soon.call { js(pad) == 0 } }
hover btn
expect("hovering opens 8px of padding either side of the icon") { soon.call { js(pad) == 8 } }
@page.mouse.move(x: 1, y: 1)
expect("leaving closes it again") { soon.call { js(pad) == 0 } }

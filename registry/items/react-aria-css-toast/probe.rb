# Toasts slide in from the right as they fade in and slide back out when
# dismissed, and several stack in one flat column, newest at the bottom.
# Motion is switched on for these steps: the run reduces it otherwise.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])

stamped = '[data-slot="toaster"] [data-slot="toast"]'
newest = %(Array.from(document.querySelectorAll('#{stamped}')).at(-1))
press_now = lambda do |element|
  x, y = js(%((() => { const b = (#{element}).getBoundingClientRect(); return [b.x + b.width / 2, b.y + b.height / 2]; })()))
  @page.mouse.move(x: x, y: y)
  sleep 0.15
  @page.mouse.click(x: x, y: y)
end
trigger = %(document.querySelector('[data-slot="toast-trigger"]'))

press_now.(trigger)
sleep 0.1
expect("a new toast slides in from the right") do
  js(%((() => { const s = getComputedStyle(#{newest}); return s.animationName === "community-react-aria-css-toast-slide-in" && parseFloat(s.translate) > 0 && parseFloat(s.opacity) < 1; })()))
end
wait 0.5
expect("and comes to rest in place") { js(%(getComputedStyle(#{newest}).translate)) == "none" && js(%(getComputedStyle(#{newest}).opacity)) == "1" }

press_now.(trigger)
wait 0.5
press_now.(trigger)
wait 0.5
boxes = js(%(Array.from(document.querySelectorAll('#{stamped}')).map((t) => { const b = t.getBoundingClientRect(); return [b.right, b.top, b.bottom, b.width, getComputedStyle(t).scale, getComputedStyle(t).transform]; })))
note "the stamped toasts (right, top, bottom, width, scale, transform)", boxes
expect("three toasts show") { boxes.size == 3 }
expect("they share one right edge and one width, unscaled") { boxes.map { _1[0].round }.uniq.size == 1 && boxes.map { _1[3].round }.uniq == [ 230 ] && boxes.all? { [ "none", "1" ].include?(_1[4]) && _1[5] == "none" } }
expect("they stack in a flat column 8px apart, newest at the bottom") { boxes.each_cons(2).all? { |a, b| (b[1] - a[2] - 8).abs < 1 } }

press_now.("#{newest}.querySelector('[data-slot=\"toast-close\"]')")
sleep 0.1
expect("a dismissed toast slides back out") do
  js(%((() => { const t = document.querySelector('#{stamped}[data-closed]'); if (!t) return false; const s = getComputedStyle(t); return s.animationName === "community-react-aria-css-toast-slide-out" && parseFloat(s.translate) > 0; })()))
end
wait 0.6
expect("and is gone once it is out") { count(stamped) == 2 }

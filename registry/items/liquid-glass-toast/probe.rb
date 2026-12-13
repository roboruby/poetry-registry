# frozen_string_literal: true

# With motion on: Notify stamps a toast into the toaster at the top right of
# the window, 16 px from its edges and 360 px wide, which comes up out of
# nothing and wears its glass. A second Notify piles the first behind the
# newest, 5% smaller and 10 px lower, saying nothing. A press on the pile
# opens it into a list under its header (Notifications, Show less and a
# cross), each toast under the one before it; the cross opens into its word
# under the pointer while Show less folds into its arrow; Show less folds the
# list back. The close button in a toast's corner and Escape on a toast
# dismiss it, a list left with one toast folds by itself, and Clear dismisses
# every toast. A toast swiped upwards leaves that way. A toast leaves by
# itself after five seconds, and waits while the pointer is on the stack.
# The template's toast is given a long timer for the steps that must not
# race it, and its five seconds back for the last.
root = "#liquid-glass-toast-demo"
toasts = %(#{root} > [data-slot="toast"])
template = %{document.querySelector("#liquid-glass-toast-news").content.querySelector('[data-slot="toast"]')}

# Polls until the check holds or the deadline passes: toasts arrive, move and
# leave on their own clocks, which a loaded machine stretches.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
staying = -> { js(%{document.querySelectorAll(#{toasts.to_json}).length}) }
# Each toast, newest first: its box, scale, the y it is moved by, its opacity, and whether it is the front one.
stack = lambda do
  js(<<~JS)
    [...document.querySelectorAll(#{toasts.to_json})].reverse().map((toast) => {
      const style = getComputedStyle(toast);
      const box = toast.getBoundingClientRect();
      return { left: box.left, top: box.top, right: box.right, width: box.width, scale: parseFloat(style.scale) || 1,
               y: parseFloat(style.translate.split(" ")[1] || "0"), opacity: parseFloat(style.opacity),
               front: toast.hasAttribute("data-front"), text: parseFloat(getComputedStyle(toast.querySelector('[data-slot="toast-title"]').parentElement).opacity) };
    })
  JS
end
head = %(#{root} [data-slot="liquid-glass-toast-head"])
listed = -> { js(%{document.querySelector(#{root.to_json}).hasAttribute("data-listed")}) }
shown = -> { js(%{document.querySelector(#{head.to_json}).hasAttribute("data-shown")}) }
width_of = ->(selector) { js(%{document.querySelector(#{selector.to_json}).getBoundingClientRect().width}) }
less = %(#{root} [data-community--liquid-glass-toast-target~="less"])
clear = %(#{root} [data-community--liquid-glass-toast-target~="clear"])

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                        { name: "prefers-reduced-motion", value: "no-preference" } ])
js(%{#{template}.setAttribute("data-poetry--core--toast-duration-value", "60000")})

expect("the toaster starts empty, a region named Notifications (F6)") do
  staying.call.zero? && attr(root, "role") == "region" && attr(root, "aria-label") == "Notifications (F6)"
end

click "#liquid-glass-toast-notify"
expect("Notify shows a toast at the top right of the window, 16 px from its edges and 360 px wide") do
  within.call(4) do
    toast = stack.call.first
    toast && toast["opacity"] == 1 && toast["top"].round == 16 && (js("innerWidth") - toast["right"]).round == 16 &&
      toast["width"].round == 360 && toast["front"]
  end
end
expect("the toast came up out of nothing on its spring, after the page leant in") do
  js(%{document.querySelector(#{toasts.to_json}).hasAttribute("data-liquid-glass-toast-met")}) &&
    js(%{getComputedStyle(document.querySelector(#{toasts.to_json})).getPropertyValue("--liquid-glass-toast-spring").startsWith("linear(")})
end
expect("the toast wears its glass: Poetry's toast is a glass host, drawn") do
  within.call(8) { js(%{document.querySelector(#{toasts.to_json}).hasAttribute("data-liquid-glass-ready")}) } &&
    attr(toasts, "data-controller").split.include?("community--liquid-glass-liquid-glass") &&
    js(%{document.querySelector(#{toasts.to_json}).firstElementChild.matches('[data-slot="liquid-glass-liquid-glass-canvas"]')})
end
expect("one toast is no pile: the header stays hidden and inert") { !listed.call && !shown.call && js(%{document.querySelector(#{head.to_json}).inert}) }

click "#liquid-glass-toast-notify"
expect("a second Notify piles the first behind the newest: 5% smaller, 10 px lower, saying nothing") do
  within.call(4) do
    front, behind = stack.call
    behind && front["front"] && !behind["front"] && (behind["scale"] - 0.95).abs < 0.005 && (behind["y"] - 10).abs < 0.5 &&
      behind["text"].zero? && front["text"] == 1
  end
end

click %(#{toasts}[data-front] [data-slot="toast-title"])
expect("a press on the pile opens it into a list under its header, each toast under the one before it") do
  within.call(4) do
    front, behind = stack.call
    listed.call && shown.call && behind["scale"] == 1 && (front["y"] - 54).abs < 0.5 &&
      (behind["top"] - (front["top"] + js(%{parseFloat(document.querySelector(#{toasts.to_json}).style.getPropertyValue("--liquid-glass-toast-height"))}) + 10)).abs < 1 &&
      behind["text"] == 1
  end
end
expect("the header names the list and holds Show less and the cross") do
  text(%(#{root} [data-slot="liquid-glass-toast-title"])) == "Notifications" &&
    attr(less, "aria-label") == "Show less" && attr(clear, "aria-label") == "Clear" && !js(%{document.querySelector(#{head.to_json}).inert})
end
narrow = width_of.call(clear)
hover clear
expect("the cross opens into its word under the pointer, and Show less folds into its arrow") do
  within.call(3) { width_of.call(clear) > narrow + 20 && width_of.call(less) < 40 }
end

click less
expect("Show less folds the list back into the pile") do
  within.call(3) { !listed.call && !shown.call && stack.call.last["scale"] < 0.96 }
end

hover %(#{toasts}[data-front])
click %(#{toasts}[data-front] [data-slot="toast-close"])
expect("the close button in the toast's corner dismisses it, and the pile of one is a toast again") do
  within.call(3) { staying.call == 1 && stack.call.first["front"] && (stack.call.first["scale"] - 1).abs < 0.001 }
end

js(%{document.querySelector(#{toasts.to_json}).focus()})
press "Escape"
expect("Escape on a toast dismisses it") { within.call(3) { staying.call.zero? } }

3.times do
  click "#liquid-glass-toast-notify"
  wait 0.3
end
expect("three toasts pile up") { within.call(4) { staying.call == 3 } }
click %(#{toasts}[data-front] [data-slot="toast-title"])
expect("the pile opens again") { within.call(3) { listed.call && shown.call } }
click clear
expect("Clear dismisses every toast, and the list folds once they have gone") do
  within.call(4) { staying.call.zero? && !listed.call && !shown.call }
end

click "#liquid-glass-toast-notify"
expect("a toast for the swipe") { within.call(4) { staying.call == 1 && stack.call.first["opacity"] == 1 } }
from = js(%{(() => { const box = document.querySelector(#{toasts.to_json}).getBoundingClientRect(); return [box.left + 60, box.top + box.height / 2]; })()})
@page.mouse.move(x: from[0], y: from[1])
@page.mouse.down
6.times { |step| @page.mouse.move(x: from[0], y: from[1] - (12 * (step + 1))) }
@page.mouse.up
expect("a toast swiped upwards leaves that way") do
  js(%{document.querySelector(#{toasts.to_json})?.getAttribute("data-swipe-direction")}) == "up" ||
    within.call(3) { staying.call.zero? }
end
expect("and is gone") { within.call(3) { staying.call.zero? } }

js(%{#{template}.setAttribute("data-poetry--core--toast-duration-value", "5000")})
click "#liquid-glass-toast-notify"
wait 0.3
click "#liquid-glass-toast-notify"
expect("two toasts with five seconds arrive") { within.call(4) { staying.call == 2 } }
click %(#{toasts}[data-front] [data-slot="toast-title"])
expect("and open into a list") { within.call(3) { listed.call && shown.call } }
js("document.activeElement.blur()")
hover %(#{root} [data-slot="liquid-glass-toast-title"])
wait 5.5
expect("they wait while the pointer is anywhere on the stack, its header included") { staying.call == 2 }
hover "#liquid-glass-toast-notify"
started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
expect("they leave by themselves once the pointer has gone, and the list folds") do
  within.call(9) { staying.call.zero? && !listed.call }
end
note("seconds they took to leave after the pointer went", (Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).round(2))

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                        { name: "prefers-reduced-motion", value: "reduce" } ])

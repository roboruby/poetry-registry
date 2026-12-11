# frozen_string_literal: true

# The handle sizes the element it names. The server renders the starting
# size and the separator's value; the arrows step 10px (50 with Shift),
# Home and End go to the bounds, a pointer drag moves the edge within them,
# a collapsible region collapses and restores with Enter, a drag released
# under its collapsed size, and the header's command buttons, and goes inert
# while collapsed; aria-valuenow follows. A vertical handle sizes a height
# from below; a disabled one refuses keys and drags; a percentage resolves
# against its container; a hidden pill shows on focus and hover; the saved
# size survives a reload.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end
box = ->(selector, side) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().#{side}").to_f }
near = ->(a, b) { (a - b).abs < 0.6 }
value_now = ->(handle) { attr(handle, "aria-valuenow").to_f }
# A pointer drag on a handle's grab zone: a press at its middle, moves to
# dx, dy in steps, a pause so the lift carries no speed, and the lift.
drag = lambda do |handle, dx, dy = 0, part: "zone"|
  start = js(<<~JS)
    (() => {
      const handle = document.querySelector(#{handle.to_json});
      handle.scrollIntoView({ block: "center", inline: "center" });
      const part = handle.querySelector('[data-slot="astryx-component-resize-handle-#{part}"]');
      const box = part.getBoundingClientRect();
      const x = box.left + box.width / 2, y = box.top + box.height / 2;
      part.dispatchEvent(new PointerEvent("pointerdown", { bubbles: true, cancelable: true, button: 0, pointerId: 7, pointerType: "mouse", isPrimary: true, clientX: x, clientY: y }));
      return [x, y];
    })()
  JS
  5.times do |index|
    share = (index + 1) / 5.0
    js(<<~JS)
      void document.querySelector(#{handle.to_json}).querySelector('[data-slot="astryx-component-resize-handle-#{part}"]')
        .dispatchEvent(new PointerEvent("pointermove", { bubbles: true, cancelable: true, pointerId: 7, pointerType: "mouse", isPrimary: true,
          clientX: #{start[0] + (dx * share)}, clientY: #{start[1] + (dy * share)} }))
    JS
    sleep 0.03
  end
  sleep 0.15
  js(<<~JS)
    void document.querySelector(#{handle.to_json}).querySelector('[data-slot="astryx-component-resize-handle-#{part}"]')
      .dispatchEvent(new PointerEvent("pointerup", { bubbles: true, cancelable: true, button: 0, pointerId: 7, pointerType: "mouse", isPrimary: true,
        clientX: #{start[0] + dx}, clientY: #{start[1] + dy} }))
  JS
end
# Focuses a handle with its trigger scrolled into view first.
focus_handle = lambda do |handle|
  js("void document.querySelector(#{handle.to_json}).scrollIntoView({ block: 'center' })")
  sleep 0.2
  focus handle
end

invoice = "#astryx-component-resize-handle-invoice-handle"
card = "#astryx-component-resize-handle-invoice"
files = "#astryx-component-resize-handle-files-handle"
panel = "#astryx-component-resize-handle-files"
terminal = "#astryx-component-resize-handle-terminal-handle"
console = "#astryx-component-resize-handle-terminal"
locked = "#astryx-component-resize-handle-locked-handle"
share = "#astryx-component-resize-handle-share-handle"
storage = "astryx-resizable:astryx-component-resize-handle-demo-files"
js("void localStorage.removeItem(#{storage.to_json})")

expect("the invoice handle is a separator for the card: vertical, named, its value 320 within 240 and 480") do
  attr(invoice, "role") == "separator" && attr(invoice, "aria-orientation") == "vertical" &&
    attr(invoice, "aria-label") == "Resize invoice preview" && attr(invoice, "aria-controls") == "astryx-component-resize-handle-invoice" &&
    attr(invoice, "aria-valuenow") == "320" && attr(invoice, "aria-valuemin") == "240" && attr(invoice, "aria-valuemax") == "480" &&
    attr(invoice, "tabindex") == "0"
end
expect("the card starts 320px wide, from the server's rule") { soon.call { near.call(box.call(card, "width"), 320) } }
expect("its pill sits on the card's side of the line, 4px off it") do
  pill = "#{invoice} [data-slot='astryx-component-resize-handle-pill']"
  near.call(box.call(pill, "right"), box.call(invoice, "left") - 4) && near.call(box.call(pill, "width"), 3) && near.call(box.call(pill, "height"), 32)
end

js(<<~JS)
  void (window.resizeEvents = [], document.addEventListener("community--astryx-component-resize-handle:resize", (event) => window.resizeEvents.push(event.detail)))
JS
focus_handle.call(invoice)
press "ArrowRight"
expect("ArrowRight grows the card by 10px and aria-valuenow follows") do
  soon.call { near.call(box.call(card, "width"), 330) && value_now.call(invoice) == 330 }
end
expect("each change dispatches :resize with the size") { soon.call { js("window.resizeEvents.at(-1)")&.dig("size") == 330 } }
press "ArrowLeft"
expect("ArrowLeft shrinks it by 10px") { soon.call { near.call(box.call(card, "width"), 320) } }
js(%(void document.querySelector(#{invoice.to_json}).dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowRight", shiftKey: true, bubbles: true, cancelable: true }))))
expect("Shift with an arrow steps 50px") { soon.call { near.call(box.call(card, "width"), 370) && value_now.call(invoice) == 370 } }
press "Home"
expect("Home goes to the minimum, 240") { soon.call { near.call(box.call(card, "width"), 240) && value_now.call(invoice) == 240 } }
press "End"
expect("End goes to the maximum, 480") { soon.call { near.call(box.call(card, "width"), 480) && value_now.call(invoice) == 480 } }
press "Home"
drag.call(invoice, 100)
expect("a drag of 100px from the minimum makes it 340") { soon.call { near.call(box.call(card, "width"), 340) && value_now.call(invoice) == 340 } }
drag.call(invoice, -500)
expect("a drag far past the minimum stops at 240") { soon.call { near.call(box.call(card, "width"), 240) } }
drag.call(invoice, 900)
expect("a drag far past the maximum stops at 480") { soon.call { near.call(box.call(card, "width"), 480) && value_now.call(invoice) == 480 } }
expect("the drag over, the handle is no longer resizing and the page's cursor is back") do
  attr(invoice, "data-resizing").nil? && js("document.body.style.cursor") == ""
end

expect("the explorer panel starts 180px wide, its handle's pill hidden at rest") do
  soon.call { near.call(box.call(panel, "width"), 180) } &&
    js("getComputedStyle(document.querySelector('#{files} [data-slot=\"astryx-component-resize-handle-pill\"]')).opacity") == "0"
end
focus_handle.call(files)
expect("keyboard focus shows the hidden pill") do
  soon.call { js("getComputedStyle(document.querySelector('#{files} [data-slot=\"astryx-component-resize-handle-pill\"]')).opacity") == "1" }
end
js(<<~JS)
  void (window.collapseEvents = [], ["collapse", "expand"].forEach((name) => document.addEventListener(`community--astryx-component-resize-handle:${name}`, (event) => window.collapseEvents.push(name))))
JS
press "Enter"
expect("Enter collapses the panel to 0, inert, and the handle announces Collapsed at its minimum") do
  soon.call do
    near.call(box.call(panel, "width"), 0) && js("document.querySelector(#{panel.to_json}).inert") &&
      attr(files, "aria-valuetext") == "Collapsed" && value_now.call(files) == 120
  end
end
expect("a collapse dispatches :collapse, and the pill moves to the other side") do
  soon.call { js("window.collapseEvents.at(-1)") == "collapse" && attr(files, "data-pill") == "end" }
end
press "Enter"
expect("Enter again restores the 180px it had") do
  soon.call { near.call(box.call(panel, "width"), 180) && !js("document.querySelector(#{panel.to_json}).inert") && attr(files, "aria-valuetext").nil? }
end
expect("an expand dispatches :expand") { soon.call { js("window.collapseEvents.at(-1)") == "expand" } }
drag.call(files, -170)
expect("a drag released under the collapsed size collapses the panel") do
  soon.call { near.call(box.call(panel, "width"), 0) && attr(files, "data-collapsed") == "" }
end
drag.call(files, 30)
expect("a drag that does not pass the collapsed size leaves it collapsed") { stays.call { near.call(box.call(panel, "width"), 0) } }
drag.call(files, 100)
expect("a drag past it reopens the panel at its minimum, 120") do
  soon.call { near.call(box.call(panel, "width"), 120) && !js("document.querySelector(#{panel.to_json}).inert") }
end
js(<<~JS)
  void (() => { const region = document.querySelector(#{panel.to_json}); region.tabIndex = -1; region.focus(); })()
JS
click text: "Hide files"
expect("the Hide files button collapses it through the handle's command") { soon.call { near.call(box.call(panel, "width"), 0) } }
click text: "Show files"
expect("the Show files button brings it back") { soon.call { near.call(box.call(panel, "width"), 120) } }
js(<<~JS)
  void (() => {
    const region = document.querySelector(#{panel.to_json}); region.focus();
    document.querySelector(#{files.to_json}).dispatchEvent(new CommandEvent("command", { command: "--collapse" }));
  })()
JS
expect("focus inside a collapsing panel moves to its handle") { soon.call { js("document.activeElement === document.querySelector(#{files.to_json})") } }
js("void document.querySelector(#{files.to_json}).dispatchEvent(new CommandEvent('command', { command: '--resize', source: Object.assign(document.createElement('button'), { value: '240' }) }))")
expect("a --resize command opens it at the button's value") { soon.call { near.call(box.call(panel, "width"), 240) && value_now.call(files) == 240 } }
expect("the size the person chose is saved under the original's key") do
  soon.call { js("JSON.parse(localStorage.getItem(#{storage.to_json}) || 'null')") == { "size" => 240, "isCollapsed" => false } }
end

expect("the terminal starts 96px tall under a horizontal separator") do
  soon.call { near.call(box.call(console, "height"), 96) } && attr(terminal, "aria-orientation") == "horizontal"
end
focus_handle.call(terminal)
press "ArrowUp"
expect("ArrowUp grows the terminal below it by 10px") { soon.call { near.call(box.call(console, "height"), 106) && value_now.call(terminal) == 106 } }
drag.call(terminal, 0, -30)
expect("a drag 30px up grows it to 136") { soon.call { near.call(box.call(console, "height"), 136) } }

expect("the disabled handle keeps its tab stop and says it is disabled, and takes no pointer") do
  attr(locked, "aria-disabled") == "true" && attr(locked, "tabindex") == "0" &&
    js("getComputedStyle(document.querySelector(#{locked.to_json})).pointerEvents") == "none"
end
focus_handle.call(locked)
press "ArrowRight"
press "Home"
drag.call(locked, 40)
expect("the disabled handle refuses keys and drags") do
  stays.call { near.call(box.call("#astryx-component-resize-handle-locked", "width"), 140) && value_now.call(locked) == 140 }
end

expect("a share of the row: 40% of its content box, at least 120px") do
  soon.call do
    row = js("document.getElementById('astryx-component-resize-handle-share-row').clientWidth").to_f
    near.call(box.call("#astryx-component-resize-handle-share", "width"), [ (row * 0.4).round, 120 ].max)
  end
end
expect("that pill sits on the content's side of the line, its own width and 4px past the line's start") do
  pill = "#{share} [data-slot='astryx-component-resize-handle-pill']"
  near.call(box.call(pill, "left"), box.call(share, "left") + 7)
end

js("void location.reload()")
sleep 1.5
expect("after a reload the explorer comes back at its saved 240px") do
  soon.call { js("document.querySelector(#{panel.to_json})") && near.call(box.call(panel, "width"), 240) && value_now.call(files) == 240 }
end
js("void localStorage.removeItem(#{storage.to_json})")

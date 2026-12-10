# frozen_string_literal: true

# The shortcuts the demo shows: their role, their spoken name and the keys
# they show, with the platform forced before the page's controllers
# connect. Off Apple platforms the page keeps what the server rendered
# (Ctrl, Alt, Shift); on an Apple platform the controller flips to ⌘ ⌃ ⌥ ⇧
# and speaks mod as Command. Then a morph's text, and one key's look.
shortcut = ->(id) { "#astryx-component-kbd-demo-#{id}" }
keys = ->(id) { js("Array.from(document.querySelector(#{shortcut.(id).to_json}).querySelectorAll('kbd'), (key) => key.textContent)") }
spoken = ->(id) { attr(shortcut.(id), "aria-label") }
menu = -> { js(%(Array.from(document.querySelectorAll("#astryx-component-kbd-demo-menu li"), (row) => row.querySelector('[data-slot="astryx-component-kbd"]').textContent))) }

# Loads the demo again with the client hints' platform (nil for none) and
# navigator.platform forced before any script runs.
platform = lambda do |hints, legacy|
  @page.evaluate_on_new_document(<<~JS)
    Object.defineProperty(navigator, "userAgentData", { value: #{hints.nil? ? "undefined" : { platform: hints }.to_json}, configurable: true })
    Object.defineProperty(navigator, "platform", { value: #{legacy.to_json}, configurable: true })
  JS
  @page.refresh
  wait 1
end

# Windows: the server's render stands.
platform.("Windows", "Win32")
expect("the shortcut is an image named by its keys as words") do
  attr(shortcut.("showcase"), "role") == "img" && spoken.("showcase") == "Control + K"
end
expect("each key is a kbd hidden from assistive technology; the shortcut is not") do
  js(%(Array.from(document.querySelectorAll('[data-slot="astryx-component-kbd"] kbd')).every((key) => key.getAttribute("aria-hidden") === "true"))) &&
    attr(shortcut.("showcase"), "aria-hidden").nil?
end
expect("mod shows Ctrl off Apple platforms") { keys.("showcase") == %w[Ctrl K] }
expect("ctrl and alt show Ctrl and Alt, and another key shows in capitals") do
  keys.("ctrl-alt-delete") == %w[Ctrl Alt DELETE] && spoken.("ctrl-alt-delete") == "Control + Alt + DELETE"
end
expect("shift shows Shift and enter its symbol") { keys.("shift-enter") == %w[Shift ↵] && spoken.("shift-enter") == "Shift + Enter" }
expect("mod+shift+p is Ctrl Shift P, spoken Control + Shift + P") do
  keys.("palette") == %w[Ctrl Shift P] && spoken.("palette") == "Control + Shift + P"
end
expect("escape and its alias esc both show Esc and are spoken Escape") do
  keys.("escape") == %w[Esc] && keys.("esc") == %w[Esc] && spoken.("escape") == "Escape" && spoken.("esc") == "Escape"
end
expect("return is enter: ↵, spoken Enter") { keys.("return") == %w[↵] && spoken.("return") == "Enter" }
expect("an arrow shows its symbol and is spoken by name") { keys.("up") == %w[↑] && spoken.("up") == "Up arrow" }
expect("the menu's shortcuts read Ctrl") { menu.() == %w[CtrlX CtrlC CtrlV CtrlZ CtrlShiftZ] }
expect("a shortcut with no modifier takes no controller") { attr(shortcut.("escape"), "data-controller").nil? }

# A client hint that names no platform falls back to navigator.platform.
platform.("", "MacIntel")
expect("with an empty client hint, navigator.platform's MacIntel is Apple: mod shows ⌘") { keys.("showcase") == %w[⌘ K] }

# The client hint wins over navigator.platform when it names one.
platform.("Windows", "MacIntel")
expect("a client hint naming Windows is not Apple, whatever navigator.platform says") { keys.("showcase") == %w[Ctrl K] }

# An Apple platform: the controller flips the keys and the name.
platform.("macOS", "MacIntel")
expect("mod shows ⌘ and is spoken Command") { keys.("showcase") == %w[⌘ K] && spoken.("showcase") == "Command + K" }
expect("ctrl and alt show ⌃ and ⌥ and keep their spoken names") do
  keys.("ctrl-alt-delete") == %w[⌃ ⌥ DELETE] && spoken.("ctrl-alt-delete") == "Control + Alt + DELETE"
end
expect("shift shows ⇧") { keys.("shift-enter") == %w[⇧ ↵] && spoken.("shift-enter") == "Shift + Enter" }
expect("mod+shift+p is ⌘ ⇧ P, spoken Command + Shift + P") do
  keys.("palette") == %w[⌘ ⇧ P] && spoken.("palette") == "Command + Shift + P"
end
expect("Esc and the arrows read the same on every platform") { keys.("escape") == %w[Esc] && keys.("up") == %w[↑] }
expect("the menu's shortcuts read ⌘") { menu.() == %w[⌘X ⌘C ⌘V ⌘Z ⌘⇧Z] }
shot "apple"

# A morph puts the server's text and name back; the controller flips again.
js(<<~JS)
  void (() => {
    const root = document.querySelector(#{shortcut.("showcase").to_json})
    const key = root.querySelector("kbd")
    key.textContent = "Ctrl"
    root.setAttribute("aria-label", "Control + K")
    key.dispatchEvent(new Event("turbo:morph-element", { bubbles: true }))
  })()
JS
wait 0.3
expect("after a morph puts Ctrl back, the Apple keys and name return") { keys.("showcase") == %w[⌘ K] && spoken.("showcase") == "Command + K" }

# The look: an inline row 4px apart; each key 20px tall and at least 20px
# wide, 4px of padding inline, the inner corner, the secondary fill over a
# 2px bottom line in the strong line colour, the foreground in 12/20 medium.
look = js(<<~JS)
  ((root) => {
    const [first, second] = root.querySelectorAll("kbd")
    const s = getComputedStyle(first)
    const swatch = (property, value) => {
      const probe = document.createElement("span")
      probe.style.setProperty(property, value)
      document.body.append(probe)
      const answer = getComputedStyle(probe).getPropertyValue(property)
      probe.remove()
      return answer
    }
    const a = first.getBoundingClientRect(), b = second.getBoundingClientRect()
    return {
      display: getComputedStyle(root).display, gap: b.left - a.right, width: b.width, height: a.height,
      padding: [s.paddingLeft, s.paddingRight], radius: s.borderTopLeftRadius, inner: swatch("border-top-left-radius", "var(--radius-sm)"),
      fill: s.backgroundColor, secondary: swatch("background-color", "var(--secondary)"),
      line: [s.borderBottomWidth, s.borderBottomStyle, s.borderBottomColor, s.borderTopWidth],
      strong: swatch("color", "color-mix(in oklab, var(--foreground) 20%, transparent)"),
      color: s.color, foreground: swatch("color", "var(--foreground)"),
      type: [s.fontSize, s.lineHeight, s.fontWeight], select: s.userSelect
    }
  })(document.querySelector(#{shortcut.("palette").to_json}))
JS
note("a key", look)
expect("the shortcut in a sentence is an inline row with 4px between its keys") { look["display"] == "inline-flex" && (look["gap"] - 4).abs < 0.5 }
expect("a one-letter key is 20px square") { (look["width"] - 20).abs < 0.5 && (look["height"] - 20).abs < 0.5 }
expect("with 4px of padding inline and the inner corner") { look["padding"] == %w[4px 4px] && look["radius"] == look["inner"] }
expect("on the secondary fill, over a 2px bottom line in the strong line colour and no other border") do
  look["fill"] == look["secondary"] && look["line"] == [ "2px", "solid", look["strong"], "0px" ]
end
expect("in the foreground, 12/20 medium, not selectable") do
  look["color"] == look["foreground"] && look["type"][0] == "12px" && (look["type"][1].to_f - 20).abs < 0.01 &&
    look["type"][2] == "500" && look["select"] == "none"
end
line = js(%(document.querySelector("#astryx-component-kbd-demo-instructions p").getBoundingClientRect().height))
note("the sentence's height, 21px in the original's own font", line)
expect("a shortcut inside a sentence keeps it on one line") { line < 30 }

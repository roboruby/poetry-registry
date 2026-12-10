# frozen_string_literal: true

# The composer's behaviour: typing wakes Send, Enter sends and Shift+Enter
# breaks the line, "@" opens the people menu and a word nobody matches
# keeps it shut, a click on the body's empty space puts the caret in the
# field, focus from the keyboard rings the body where a click's does not,
# and the look: the shadow, the flat border, the status bars tucked behind
# the body, Stop on the secondary fill, and a disabled composer.
#
# The demo has no server, so every submit is held back and recorded.
js(<<~JS)
  (() => {
    window.chatComposerSent = [];
    document.addEventListener("submit", (event) => {
      event.preventDefault();
      window.chatComposerSent.push([event.target.id, new FormData(event.target).get("message")]);
    }, true);
  })()
JS
sent = -> { js("window.chatComposerSent") }
style = ->(selector, property) { js(%(getComputedStyle(document.querySelector(#{selector.to_json}))[#{property.to_json}])) }
body_of = ->(name) { %([data-slot="astryx-component-chat-composer-body"]:has(##{"chat-composer-demo-#{name}"})) }

# A menu first, with a word nobody answers to: Poetry's menu and this
# controller must not fight over the DOM.
mentions = "#chat-composer-demo-mentions"
menu = %(#{mentions} [data-slot="composer-menu"])
click "#{mentions}-input"
type "@zz"
expect("a word nobody matches keeps the people menu shut") { !visible?(menu) }
press "Backspace"
press "Backspace"
shown = -> { js(%(Array.from(document.querySelectorAll('#{menu} [role="option"]')).filter((o) => o.checkVisibility()).map((o) => o.dataset.label))) }
expect("\"@\" alone opens it, all four people listed") { visible?(menu) && shown.call.size == 4 }
type "jor"
expect("\"@jor\" narrows it to Jordan Lee") { shown.call == [ "Jordan Lee" ] }
press "Enter"
expect("Enter chooses Jordan, writes @jordan and sends nothing") do
  value("#{mentions}-input").start_with?("@jordan") && sent.call.empty?
end
expect("the menu is placed against the body, over it at its full width") do
  js(<<~JS)
    (() => {
      const menu = document.querySelector('#{menu}');
      menu.hidden = false;
      const m = menu.getBoundingClientRect(), b = document.querySelector('#{body_of.call("mentions")}').getBoundingClientRect();
      menu.hidden = true;
      return Math.abs(m.width - b.width) < 1 && m.bottom <= b.top + 1;
    })()
  JS
end

# Typing wakes Send; Shift+Enter breaks the line; Enter sends.
simple = "#chat-composer-demo-simple"
send_button = %(#{simple} [data-slot="composer-send"])
expect("an empty composer dims Send") { attr(simple, "data-empty") == "" && style.call(send_button, "opacity") == "0.5" }
click "#{simple}-input"
type "Hello"
expect("typing brings Send to full strength") { attr(simple, "data-empty").nil? && style.call(send_button, "opacity") == "1" }
# Shift is held through the browser's own keyboard, so the line break is the field's.
@page.keyboard.hold(:Shift) { @page.keyboard.type(:Enter) }
wait 0.2
type "world"
expect("Shift+Enter breaks the line and sends nothing") { value("#{simple}-input") == "Hello\nworld" && sent.call.empty? }
press "Enter"
expect("Enter sends the message from the composer's form") { sent.call == [ [ "chat-composer-demo-simple-form", "Hello\nworld" ] ] }

# The field: the original's 14px type on a 22px line, 4px each side.
field = "#{simple}-input"
expect("the field's type is 14px on a 22px line, padded 4px each side") do
  style.call(field, "fontSize") == "14px" && style.call(field, "lineHeight") == "22px" &&
    style.call(field, "paddingLeft") == "4px" && style.call(field, "paddingTop") == "0px"
end
expect("the field grows to eight lines and no further") { style.call(field, "maxHeight") == "176px" }

# A click on the body's empty space puts the caret in the field.
js("document.activeElement.blur()")
click %(#{body_of.call("compact")} [data-slot="astryx-component-chat-composer-footer-start"])
expect("a click on the footer's empty space focuses the field") { js("document.activeElement.id") == "chat-composer-demo-compact-input" }
click text: "Settings"
expect("a footer button keeps its own click and sends nothing") do
  js("document.activeElement.getAttribute('data-slot')") == "button" && sent.call.size == 1
end

# Focus from the keyboard rings the body; a click's does not.
full = body_of.call("full")
click "#chat-composer-demo-full-input"
expect("a click into the field leaves the body unringed") do
  attr(full, "data-keyboard-focus").nil? && style.call(full, "outlineStyle") == "none"
end
focus %(#{full} [aria-label="Attach file"])
press "Tab"
expect("Tab from the header's Attach file reaches the field") { js("document.activeElement.id") == "chat-composer-demo-full-input" }
expect("and the body is ringed, 2px in the ring colour, 3px off") do
  attr(full, "data-keyboard-focus") == "" && style.call(full, "outlineStyle") == "solid" &&
    style.call(full, "outlineWidth") == "2px" && style.call(full, "outlineOffset") == "3px"
end
expect("focus inside raises the shadow to the medium one") { style.call(full, "boxShadow").include?("12px") }
press "Tab"
expect("Tab on to Auto takes the ring off the body") { attr(full, "data-keyboard-focus").nil? }

# The look at rest.
simple_body = body_of.call("simple")
radius = js(%(getComputedStyle(document.querySelector('[data-slot="astryx-component-chat-composer"]')).getPropertyValue("--radius-xl").trim()))
note("the theme's container corner (--radius-xl)", radius)
expect("the body takes the container corner, padded 12px, with the low shadow") do
  style.call(simple_body, "borderTopLeftRadius").to_f.positive? && style.call(simple_body, "paddingTop") == "12px" &&
    style.call(simple_body, "boxShadow").include?("8px")
end
expect("Send is a 32px circle on the primary fill") do
  style.call(send_button, "width") == "32px" && style.call(send_button, "height") == "32px" && style.call(send_button, "borderTopLeftRadius") == "9999px"
end
flat = body_of.call("flat")
expect("the flat composer has a 1px border and no shadow, its content where the raised one's is") do
  style.call(flat, "borderTopWidth") == "1px" && style.call(flat, "boxShadow") == "none" && style.call(flat, "paddingTop") == "11px"
end
expect("compact tightens the body to 8px") { style.call(body_of.call("compact"), "paddingTop") == "8px" }

stop = %(#chat-composer-demo-streaming [data-slot="composer-stop"])
secondary = js(<<~JS)
  (() => {
    const probe = document.createElement("div");
    probe.style.setProperty("background-color", "var(--secondary)");
    document.body.append(probe);
    const colour = getComputedStyle(probe).backgroundColor;
    probe.remove();
    return colour;
  })()
JS
expect("a running composer shows Stop, named Stop, on the secondary fill") do
  attr(stop, "aria-label") == "Stop" && count(%(#chat-composer-demo-streaming [data-slot="composer-send"])).zero? &&
    style.call(stop, "backgroundColor") == secondary
end
expect("Stop names the hidden Stop form") { attr(stop, "form") == "chat-composer-demo-streaming-stop" }

expect("the error bar sits before the body, tucked under it by its corner") do
  js(<<~JS)
    (() => {
      const bar = document.querySelector('[data-slot="astryx-component-chat-composer-status"][data-type="error"]');
      const b = document.querySelector('#{body_of.call("error")}').getBoundingClientRect(), r = bar.getBoundingClientRect();
      const corner = parseFloat(getComputedStyle(bar).borderTopLeftRadius);
      return bar.getAttribute("role") === "alert" && corner > 0 && Math.abs(r.bottom - corner - b.top) < 1 && bar.textContent.includes("Failed to send message");
    })()
  JS
end
expect("the warning bar sits after the body, a status") do
  js(<<~JS)
    (() => {
      const bar = document.querySelector('[data-slot="astryx-component-chat-composer-status"][data-type="warning"]');
      const b = document.querySelector('#{body_of.call("warning")}').getBoundingClientRect(), r = bar.getBoundingClientRect();
      const corner = parseFloat(getComputedStyle(bar).borderBottomLeftRadius);
      return bar.getAttribute("role") === "status" && corner > 0 && Math.abs(r.top + corner - b.bottom) < 1;
    })()
  JS
end

disabled = "#chat-composer-demo-disabled"
expect("a disabled composer dims and disables its field and Send") do
  style.call(%([data-slot="astryx-component-chat-composer"]:has(#{disabled})), "opacity") == "0.6" &&
    js(%(document.querySelector('#{disabled}-input').disabled && document.querySelector('#{disabled} [data-slot="composer-send"]').disabled))
end

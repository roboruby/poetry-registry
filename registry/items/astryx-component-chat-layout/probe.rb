# The demo's conversation opens at the newest message with the pill
# hidden, once the controller has measured the dock. A composer that grows
# while the reader sits at the bottom keeps the newest message in view
# above it. Scrolled to the top, the pill shows, collapsed and named
# Scroll to bottom; pressed, the transcript returns to the bottom and the
# pill hides, focus moving to the transcript. A row added while scrolled
# up expands it to New messages; the reader reaching the bottom collapses
# it. A composer that grows while the reader is scrolled up leaves them
# where they are. The rows are spaced by the list's density: balanced in
# the conversation, compact in the new conversation, which shows its empty
# state until a row arrives.

viewport = '[data-slot="message-scroller-viewport"]:has(> #astryx-component-chat-layout-demo-messages)'
pill_button = '[data-slot="astryx-component-chat-layout"]:has(#astryx-component-chat-layout-demo-messages) ' \
              '[data-slot="astryx-component-chat-layout-scroll-button-pill"] > [data-slot="button"]'

# The layouts' parts and the pill's state, read in the page.
js(<<~JS)
  (() => {
  window.chatProbe = {
    layout(name) {
      return document.getElementById(`${name}-messages`).closest('[data-slot="astryx-component-chat-layout"]');
    },
    part(name, slot) { return this.layout(name).querySelector(`[data-slot="${slot}"]`); },
    viewport() { return this.part("astryx-component-chat-layout-demo", "message-scroller-viewport"); },
    distance() { const v = this.viewport(); return v.scrollHeight - v.clientHeight - v.scrollTop; },
    pill() {
      const p = this.part("astryx-component-chat-layout-demo", "astryx-component-chat-layout-scroll-button");
      const b = p.querySelector('[data-slot="button"]');
      return { active: p.dataset.active, expanded: p.dataset.expanded, inert: p.hasAttribute("inert"),
               name: b.innerText.replace(/\\s+/g, " ").trim(),
               width: Math.round(p.firstElementChild.getBoundingClientRect().width) };
    },
    dockGap() {
      const rows = this.layout("astryx-component-chat-layout-demo").querySelectorAll('[data-slot="message-scroller-item"]');
      const dock = this.part("astryx-component-chat-layout-demo", "astryx-component-chat-layout-dock");
      return dock.getBoundingClientRect().top - rows[rows.length - 1].getBoundingClientRect().bottom;
    },
    blur(name) {
      const b = this.part(name, "astryx-component-chat-layout-blur");
      return [Math.round(b.getBoundingClientRect().height), getComputedStyle(b).backdropFilter];
    },
    addRow(id) {
      const rows = document.getElementById("astryx-component-chat-layout-demo-messages");
      const items = rows.querySelectorAll('[data-slot="message-scroller-item"]');
      const row = items[items.length - 1].cloneNode(true);
      row.dataset.messageId = id;
      row.querySelector("p").textContent = "One more thing: the Tabs too?";
      rows.append(row);
      return true;
    },
    emptyShown() {
      const e = this.part("astryx-component-chat-layout-demo-empty", "astryx-component-chat-layout-empty");
      return getComputedStyle(e).display !== "none";
    },
    addFirstRow() {
      const row = document.createElement("div");
      row.dataset.slot = "message-scroller-item";
      row.dataset.messageId = "first";
      row.textContent = "Hello";
      document.getElementById("astryx-component-chat-layout-demo-empty-messages").append(row);
      return true;
    },
    onTranscript() { return document.activeElement === this.viewport(); },
    // The dock's height as written on the root, and as measured.
    dock() {
      const layout = this.layout("astryx-component-chat-layout-demo");
      const dock = this.part("astryx-component-chat-layout-demo", "astryx-component-chat-layout-dock");
      return [layout.style.getPropertyValue("--astryx-component-chat-layout-dock"),
              `${Math.round(dock.getBoundingClientRect().height)}px`];
    },
    scrollTop() { return this.viewport().scrollTop; },
    // The rows' gap, sides and top padding.
    rows(name) {
      const style = getComputedStyle(this.part(name, "message-scroller-content"));
      return [style.rowGap, style.paddingInlineStart, style.paddingTop];
    },
    // A draft in the composer's field, as typed: the field grows with its
    // lines. (Enter in the demo's composer would post its form.)
    draft(text) {
      const field = document.getElementById("astryx-component-chat-layout-demo-composer-input");
      field.value = text;
      field.dispatchEvent(new Event("input", { bubbles: true }));
      return true;
    }
  };
  return true;
  })()
JS

distance = -> { js("chatProbe.distance()") }
pill = -> { js("chatProbe.pill()") }
hidden = -> { pill.call.values_at("active", "inert") == [ "false", true ] }
# Polls until the block holds, for up to five seconds.
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

expect("the dock is measured onto the root") do
  poll.call { written, measured = js("chatProbe.dock()"); written == measured }
end
expect("the conversation opens at its end, within 2px, with the pill hidden") do
  poll.call { distance.call.abs <= 2 && hidden.call }
end
expect("the newest message ends 40px above the dock (16px of the rows' padding and 24px)") do
  gap = js("chatProbe.dockGap()")
  note "newest message to dock", gap
  (gap - 40).abs < 1.5
end
expect("the rows are a balanced list: 16px apart, 16px at the sides and top") do
  js('chatProbe.rows("astryx-component-chat-layout-demo")') == %w[16px 16px 16px]
end
expect("the frosted layer is 100px tall with a 12px backdrop blur") do
  js('chatProbe.blur("astryx-component-chat-layout-demo")') == [ 100, "blur(12px)" ]
end

# The composer grows by three lines while the reader sits at the bottom.
resting_dock = js("chatProbe.dock()").first
js('chatProbe.draft("Three lines\\nof a draft\\nstill\\ngrowing")')
expect("a composer that grows with the reader at the bottom keeps the newest message 40px above the dock") do
  poll.call { js("chatProbe.dock()").first.to_i > resting_dock.to_i } &&
    poll.call { distance.call.abs <= 2 && (js("chatProbe.dockGap()") - 40).abs < 1.5 } && hidden.call
end
js('chatProbe.draft("")')
expect("emptied, the composer shrinks back and the transcript is still at its end") do
  poll.call { js("chatProbe.dock()").first == resting_dock } && poll.call { distance.call.abs <= 2 } && hidden.call
end

focus viewport
press "Home"
expect("scrolled to the top, the pill shows collapsed, named Scroll to bottom") do
  poll.call { pill.call["active"] == "true" } &&
    pill.call.values_at("expanded", "inert", "name", "width") == [ "false", false, "Scroll to bottom", 32 ]
end

click pill_button
expect("pressed, the transcript returns to the bottom and the pill hides") do
  poll.call { distance.call.abs < 2 && hidden.call }
end
expect("focus moves from the hidden pill to the transcript") { js("chatProbe.onTranscript()") }

press "Home"
poll.call { pill.call["active"] == "true" }
js('chatProbe.addRow("turn-new")')
expect("a row added while scrolled up expands the pill to New messages") do
  poll.call { pill.call["expanded"] == "true" } && pill.call["name"] == "New messages" && pill.call["width"] > 100
end
expect("the reader stays where they were") { distance.call > 100 }

focus pill_button
press "Enter"
expect("pressed from the keyboard, the transcript is at the bottom and the pill collapsed and hidden") do
  poll.call { distance.call.abs < 2 && hidden.call } && pill.call["expanded"] == "false"
end
expect("focus is on the transcript again") { js("chatProbe.onTranscript()") }

press "Home"
poll.call { pill.call["active"] == "true" }
js('chatProbe.addRow("turn-new-2")')
poll.call { pill.call["expanded"] == "true" }
press "End"
expect("scrolling back to the bottom collapses and hides it") do
  poll.call { hidden.call && pill.call["expanded"] == "false" }
end

# Scrolled up, the reader is not moved when the composer grows.
press "Home"
poll.call { pill.call["active"] == "true" }
top = js("chatProbe.scrollTop()")
js('chatProbe.draft("Two lines\\nof a draft")')
expect("a composer that grows while the reader is scrolled up leaves them where they are") do
  poll.call { js("chatProbe.dock()").first.to_i > resting_dock.to_i } &&
    (js("chatProbe.scrollTop()") - top).abs < 1 && distance.call > 100 && pill.call["active"] == "true"
end
js('chatProbe.draft("")')
poll.call { js("chatProbe.dock()").first == resting_dock }

expect("the new conversation shows its empty state, with an 80px frosted layer") do
  js("chatProbe.emptyShown()") && js('chatProbe.blur("astryx-component-chat-layout-demo-empty")').first == 80
end
expect("its rows are a compact list: 8px apart, 12px at the sides, 8px at the top") do
  js('chatProbe.rows("astryx-component-chat-layout-demo-empty")') == %w[8px 12px 8px]
end
js("chatProbe.addFirstRow()")
expect("a first row puts the empty state away") { poll.call { !js("chatProbe.emptyShown()") } }

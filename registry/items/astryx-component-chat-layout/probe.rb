# The demo's conversation opens at the newest message with the pill
# hidden. Scrolled to the top, the pill shows, collapsed and named Scroll
# to bottom; pressed, the transcript returns to the bottom and the pill
# hides, focus moving to the transcript. A row added while scrolled up
# expands it to New messages; the reader reaching the bottom collapses it.
# The new conversation shows its empty state until a row arrives.

viewport = '[data-slot="message-scroller-viewport"]:has(> #astryx-component-chat-layout-demo-messages)'
pill_button = '[data-slot="astryx-component-chat-layout"]:has(#astryx-component-chat-layout-demo-messages) ' \
              '[data-slot="astryx-component-chat-layout-scroll-button-pill"] > [data-slot="button"]'

# The layouts' parts and the pill's state, read in the page.
js(<<~JS)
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
    onTranscript() { return document.activeElement === this.viewport(); }
  };
  true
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

expect("the conversation opens at the newest message, the pill hidden") do
  poll.call { distance.call.abs < 2 } && hidden.call
end
expect("the newest message ends 40px above the dock (16px of the rows' padding and 24px)") do
  gap = js("chatProbe.dockGap()")
  note "newest message to dock", gap
  (gap - 40).abs < 1.5
end
expect("the frosted layer is 100px tall with a 12px backdrop blur") do
  js('chatProbe.blur("astryx-component-chat-layout-demo")') == [ 100, "blur(12px)" ]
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

expect("the new conversation shows its empty state, with an 80px frosted layer") do
  js("chatProbe.emptyShown()") && js('chatProbe.blur("astryx-component-chat-layout-demo-empty")').first == 80
end
js("chatProbe.addFirstRow()")
expect("a first row puts the empty state away") { poll.call { !js("chatProbe.emptyShown()") } }

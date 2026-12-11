# frozen_string_literal: true

# The list is a polite log and a tab stop whose ring sits inside its box.
# A short list rests at the bottom, padded by its density; align: :top
# starts it at the top, and a full one scrolls inside its own box. The
# empty state shows centred and gives way to a row, or to the rows an
# older frame's answer brings. The spinner sits above the rows while older
# ones load; older_url: is a lazy Turbo frame, and the answer to its
# request is the frame alone, the next frame above the older rows. The
# messages take the list's density, and streaming: marks the log busy.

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

js(<<~JS)
  void (window.listProbe = {
    log(name) { return document.getElementById(`astryx-component-chat-message-list-${name}`); },
    column(name) { return document.getElementById(`astryx-component-chat-message-list-${name}-messages`); },
    // The rows' first and last edges against the log's, in pixels.
    edges(name) {
      const log = this.log(name).getBoundingClientRect();
      const rows = [...this.column(name).children].filter((row) => !row.dataset.slot?.startsWith("astryx-component-chat-message-list-"));
      const first = rows[0].getBoundingClientRect(), last = rows[rows.length - 1].getBoundingClientRect();
      return { top: Math.round(first.top - log.top), bottom: Math.round(log.bottom - last.bottom) };
    },
    empty() { return this.column("empty").querySelector('[data-slot="astryx-component-chat-message-list-empty"]'); },
    frames() { return document.getElementById("astryx-component-chat-message-list-frames").content; }
  })
JS

# The log
conversation = "#astryx-component-chat-message-list-conversation"
expect("the conversation is a polite log and a tab stop, not busy") do
  js(%((() => { const log = document.querySelector(#{conversation.to_json});
    return [log.getAttribute("role"), log.getAttribute("aria-live"), log.getAttribute("tabindex"), log.hasAttribute("aria-busy")].join("|") })())) ==
    "log|polite|0|false"
end

js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-chat-message-list-probe-before"; before.textContent = "Before";
  const box = document.querySelector(#{conversation.to_json}).parentElement; box.parentElement.insertBefore(before, box); before.focus(); })()))
press "Tab"
expect("Tab reaches the log") { soon.call { js("document.activeElement.matches(#{conversation.to_json})") } }
expect("its ring is 2px solid in the ring colour, inside its box") do
  soon.call do
    js(%((() => { const style = getComputedStyle(document.activeElement); const probe = document.createElement("i"); probe.style.color = "var(--ring)";
      document.body.append(probe); const ring = getComputedStyle(probe).color; probe.remove();
      return [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor === ring].join("|") })())) == "solid|2px|-2px|true"
  end
end
js(%(void document.getElementById("astryx-component-chat-message-list-probe-before").remove()))

# Where the rows rest
expect("a short list rests at the bottom: the last message ends at the column's 16px padding") do
  edges = js("listProbe.edges('conversation')")
  edges["bottom"] == 16 && edges["top"] > 100
end
expect("align: :top starts the rows at the top, 16px in, spaced by gap: 2 (8px)") do
  edges = js("listProbe.edges('top')")
  edges["top"] == 16 && edges["bottom"] > 80 &&
    js("getComputedStyle(listProbe.column('top')).rowGap") == "8px" && attr("#astryx-component-chat-message-list-top", "data-gap") == "2"
end
expect("a full list scrolls inside its own box, which keeps its height") do
  js(%((() => { const log = listProbe.log("top"); const box = log.parentElement.getBoundingClientRect().height; const column = listProbe.column("top");
    for (let i = 0; i < 12; i++) column.append(column.lastElementChild.cloneNode(true));
    const held = Math.round(log.parentElement.getBoundingClientRect().height) === Math.round(box);
    return held && getComputedStyle(log).overflowY === "auto" && log.scrollHeight > log.clientHeight + 100 })()))
end

# The empty state
expect("the empty state shows, centred in the list") do
  js(%((() => { const empty = listProbe.empty(); const inner = empty.firstElementChild.getBoundingClientRect(); const log = listProbe.log("empty").getBoundingClientRect();
    return getComputedStyle(empty).display === "flex" && Math.abs((inner.top + inner.bottom) / 2 - (log.top + log.bottom) / 2) < 1.5 &&
      Math.abs((inner.left + inner.right) / 2 - (log.left + log.right) / 2) < 1.5 })()))
end
js(%(void (() => { const frame = document.createElement("turbo-frame"); frame.id = "astryx-component-chat-message-list-probe-answered";
  frame.dataset.slot = "astryx-component-chat-message-list-older";
  frame.append(document.querySelector('[data-slot="astryx-component-chat-message-list-loading"]').cloneNode(true)); listProbe.column("empty").prepend(frame); })()))
expect("an older frame waiting for its answer is a box Turbo can see scroll into view, beside the empty state") do
  js(%((() => { const frame = document.getElementById("astryx-component-chat-message-list-probe-answered");
    return getComputedStyle(frame).display === "block" && frame.getBoundingClientRect().height > 30 && getComputedStyle(listProbe.empty()).display === "flex" })()))
end
js(%(void (() => { const frame = document.getElementById("astryx-component-chat-message-list-probe-answered");
  frame.replaceChildren(document.querySelector('[data-slot="astryx-component-chat-message"]').cloneNode(true)); frame.setAttribute("complete", ""); })()))
expect("answered, the frame lays out as its rows, and the empty state gives way to them") do
  soon.call do
    js(%((() => { const frame = document.getElementById("astryx-component-chat-message-list-probe-answered");
      return getComputedStyle(frame).display === "contents" && getComputedStyle(listProbe.empty()).display === "none" })()))
  end
end
js(%(void document.getElementById("astryx-component-chat-message-list-probe-answered").remove()))
expect("without it the empty state is back") { soon.call { js("getComputedStyle(listProbe.empty()).display") == "flex" } }
js(%(void listProbe.column("empty").append(document.querySelector('[data-slot="astryx-component-chat-system-message"]').cloneNode(true))))
expect("a row appended to <id>-messages hides the empty state") { soon.call { js("getComputedStyle(listProbe.empty()).display") == "none" } }

# Older messages
expect("while older rows load, a centred spinner named Loading sits above the rows") do
  js(%((() => { const first = listProbe.column("loading").firstElementChild; const bar = first.querySelector('[role="progressbar"]');
    const row = first.getBoundingClientRect(), mark = bar.getBoundingClientRect();
    return first.dataset.slot === "astryx-component-chat-message-list-loading" && bar.getAttribute("aria-label") === "Loading" &&
      Math.abs((row.left + row.right) / 2 - (mark.left + mark.right) / 2) < 1.5 })()))
end
expect("older_url: puts a lazy Turbo frame holding the spinner above the rows, its links leaving the frame") do
  js(%((() => { const column = listProbe.frames().querySelector('[data-slot="astryx-component-chat-message-list-column"]'); const frame = column.firstElementChild;
    return [frame.tagName, frame.dataset.slot, frame.getAttribute("src"), frame.getAttribute("loading"), frame.getAttribute("target"),
      frame.id.startsWith("astryx-component-chat-message-list-older-"), !!frame.querySelector('[role="progressbar"]'),
      column.id].join("|") })())) ==
    "TURBO-FRAME|astryx-component-chat-message-list-older|/conversations/7/messages?before=41|lazy|_top|true|true|astryx-component-chat-message-list-paged-messages"
end
expect("frame: answers the request with the frame alone: the next frame, then the older rows at the list's density") do
  js(%((() => { const answer = listProbe.frames().getElementById("astryx-component-chat-message-list-older-answered");
    const [next, row] = answer.children;
    return [answer.tagName, answer.parentNode === listProbe.frames(), !answer.querySelector('[role="log"]'), next.getAttribute("src"),
      next.getAttribute("loading"), row.dataset.slot, row.dataset.density].join("|") })())) ==
    "TURBO-FRAME|true|true|/conversations/7/messages?before=21|lazy|astryx-component-chat-message|compact"
end
expect("the visible lists start no request for older rows") do
  stays.call { js(%(document.querySelectorAll('turbo-frame[data-slot="astryx-component-chat-message-list-older"][busy], turbo-frame[data-slot="astryx-component-chat-message-list-older"][src]').length)) == 0 }
end

# Density and streaming
expect("each density spaces and pads the rows, and its messages take it") do
  js(%((() => #{%w[compact balanced spacious].to_json}.map((name) => { const style = getComputedStyle(listProbe.column(name));
    const densities = [...listProbe.column(name).querySelectorAll('[data-slot="astryx-component-chat-message"]')].map((m) => m.dataset.density);
    return [name, style.rowGap, style.paddingTop, style.paddingLeft, [...new Set(densities)].join(",")].join(" "); }).join("|"))())) ==
    "compact 8px 8px 12px compact|balanced 16px 16px 16px balanced|spacious 24px 24px 24px spacious"
end
expect("streaming: true marks the log aria-busy, and a message's own density wins") do
  js(%((() => { const log = listProbe.frames().getElementById("astryx-component-chat-message-list-streaming");
    return [log.getAttribute("aria-busy"), log.querySelector('[data-slot="astryx-component-chat-message"]').dataset.density].join("|") })())) == "true|spacious"
end

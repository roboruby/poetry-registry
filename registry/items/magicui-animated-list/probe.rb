# frozen_string_literal: true

# Items added after load arrive as the original's do: one at a time, a
# delay apart, after the server's own, each springing in from nothing at
# its top while the items below slide down; a removed item shrinks away
# before it goes, and a replaced one shows at once. Under reduced motion,
# where the proof starts, an added item shows at once. Then the steps turn
# motion on for the page (data-motion="full", the switch poetry-motion
# reads) and put back a copy of the list cut to its last three items at a
# 300 ms delay, so the controller connects again with a short sequence to
# keep. Turbo Streams sent from the page add two items, remove one and
# replace one, each once the step before it is over.
#
# No step reads the page at a set time: on a busy machine a frame, a timer
# and a stream all come late, by as much as they like. What happened is
# kept in the order it happened. An item's turn is held between two timers
# the steps set just before and just after the same moment: a late page
# runs its timers late and still in their order.
# A spring is read at set points of its own time as it starts, held still
# for the reading and then let go.
stream = <<~JS
  window.probeStream = (action, target, html) => {
    const element = document.createElement("turbo-stream");
    element.setAttribute("action", action);
    element.setAttribute("target", target);
    const template = document.createElement("template");
    template.innerHTML = html || "";
    element.append(template);
    document.body.append(element);
  };
  window.probeItem = (id, text) => `<div id="${id}" class="w-full"><figure class="rounded-2xl bg-card p-4 shadow-md">${text}</figure></div>`;
JS
js("(() => { #{stream}; return true; })()")

# Waits until the page answers true, for twenty seconds at most.
comes = ->(code) { 200.times.any? { js(code) || (wait(0.1) && false) } }

js(%(probeStream("prepend", "notifications", probeItem("arrival-0", "Arrival zero"))))
comes.call(%(!!document.getElementById("arrival-0")))
expect("under reduced motion an added item shows at once") do
  js(%((() => { const item = document.getElementById("arrival-0"); return !!item && getComputedStyle(item).display !== "none"; })()))
end

js(<<~JS)
  (() => {
    document.documentElement.dataset.motion = "full";
    const list = document.getElementById("notifications");
    const copy = list.cloneNode(false);
    copy.setAttribute("data-community--magicui-animated-list-delay-value", "300");
    const kept = Array.from(list.querySelectorAll(':scope > [data-slot="magicui-animated-list-item"]')).slice(-3);
    kept.forEach((item, index) => {
      const clone = item.cloneNode(true);
      clone.style.setProperty("--magicui-animated-list-delay", `${(kept.length - 1 - index) * 300}ms`);
      copy.append(clone);
    });
    const oldTop = copy.firstElementChild;
    const seen = { events: [], frames: [], moves: {}, over: false };
    window.listSeen = seen;

    const started = performance.now();
    const now = () => performance.now() - started;
    const say = (id, what) => seen.events.push([now(), id, what]);
    const drawn = (item) => {
      const style = getComputedStyle(item);
      return { display: style.display, opacity: Number(style.opacity), scale: Number(style.scale === "none" ? 1 : style.scale),
               top: item.getBoundingClientRect().top - copy.getBoundingClientRect().top,
               below: oldTop.getBoundingClientRect().top - copy.getBoundingClientRect().top };
    };

    // Every spring the controller gives an item, read at 0, 100 and 500 ms
    // of its 500 as it starts.
    const follow = (item) => {
      item.animate = (...given) => {
        const animation = Element.prototype.animate.apply(item, given);
        animation.pause();
        (seen.moves[item.id] ||= []).push([0, 100, 500].map((time) => { animation.currentTime = time; return drawn(item); }));
        animation.currentTime = 0;
        animation.play();
        animation.finished.then(() => say(item.id, "sprung"));
        return animation;
      };
    };

    // An arrival's turn: a delay after the last one, the server's third
    // item's at 600 ms being the first, or after now when that is past.
    let last;
    new MutationObserver((records) => {
      for (const { type, target, addedNodes, removedNodes } of records) {
        for (const node of addedNodes) if (node.id) { say(node.id, "added"); follow(node); }
        for (const node of removedNodes) if (node.id) say(node.id, "gone");
        if (type !== "attributes" || !target.id.startsWith("arrival-")) continue;
        if (target.style.display !== "none") { say(target.id, "shown"); continue; }
        say(target.id, "held");
        last = Math.max(now(), last) + 300;
        seen.events.push([last, target.id, "due"]);
        setTimeout(() => say(target.id, "just before"), last - 20 - now());
        setTimeout(() => say(target.id, "just after"), last + 60 - now());
      }
    }).observe(copy, { childList: true, subtree: true, attributes: true, attributeFilter: ["style"] });

    const frame = () => {
      const turn = oldTop.getAnimations()[0];
      const items = ["arrival-1", "arrival-2"].map((id) => document.getElementById(id)).map((item) => (item ? getComputedStyle(item).display : null));
      seen.frames.push([now(), ...items, turn ? turn.currentTime : null, Number(getComputedStyle(oldTop).opacity)]);
      if (!seen.over) requestAnimationFrame(frame);
    };
    const until = (test) => new Promise((resolve, reject) => {
      const from = now();
      const look = () => (test() ? resolve() : now() - from > 15000 ? reject(new Error(`it never came: ${test}`)) : requestAnimationFrame(look));
      look();
    });
    const happened = (id, what) => seen.events.some(([, one, word]) => one === id && word === what);

    last = now() + 600;
    list.replaceWith(copy);
    requestAnimationFrame(frame);
    setTimeout(() => probeStream("prepend", "notifications", probeItem("arrival-1", "Arrival one")), 100);
    setTimeout(() => probeStream("prepend", "notifications", probeItem("arrival-2", "Arrival two")), 150);
    (async () => {
      await until(() => happened("arrival-1", "sprung") && happened("arrival-2", "sprung"));
      seen.rest = drawn(document.getElementById("arrival-1"));
      await until(() => !oldTop.getAnimations().length);
      probeStream("remove", "arrival-1");
      await until(() => happened("arrival-1", "gone"));
      probeStream("replace", "arrival-2", probeItem("arrival-2", "Arrival two again"));
      await until(() => document.getElementById("arrival-2")?.textContent.includes("again"));
      const second = document.getElementById("arrival-2");
      seen.replaced = { ...drawn(second), moving: second.getAnimations().length };
    })().catch((error) => { seen.wrong = error.message; }).finally(() => { seen.over = true; });
    return true;
  })()
JS
comes.call("window.listSeen.over")
seen = js("window.listSeen")
expect("every step came") { seen["over"] && seen["wrong"].nil? }
note("what never came", seen["wrong"]) if seen["wrong"]

happened = ->(id) { seen["events"].select { |_, one, _| one == id }.sort_by(&:first).map(&:last) - [ "due", "just before", "just after" ] }
at = ->(id, what) { seen["events"].find { |_, one, word| one == id && word == what }&.first }
between = ->(from, to) { from && to ? seen["frames"].select { |time, *| time.between?(from, to) } : [] }
in_turn = ->(id) { seen["events"].filter_map { |_, one, word| word if one == id && [ "just before", "shown", "just after" ].include?(word) }.first(3) == [ "just before", "shown", "just after" ] }
note("ms from the list put back: each arrival added, due, shown", %w[arrival-1 arrival-2].map { |id| %w[added due shown].map { |what| at.call(id, what)&.round } })
arriving, leaving = seen["moves"]["arrival-1"]

expect("the server's three items still come in turn: the top one 0.6 s after the first") do
  waiting, come = seen["frames"].reject { |*, time, _| time&.between?(600, 1_100) }.partition { |*, time, _| time && time < 600 }
  waiting.any? && come.any? && waiting.all? { |*, opacity| opacity.zero? } && come.all? { |*, opacity| opacity > 0.99 }
end
expect("a streamed item is in the list but held back until its turn") do
  %w[arrival-1 arrival-2].each_with_index.all? do |id, index|
    happened.call(id).first(3) == %w[added held shown] &&
      between.call(at.call(id, "held"), at.call(id, "shown")).all? { |frame| frame[index + 1] == "none" }
  end
end
expect("it shows a delay after the server's last turn") { in_turn.call("arrival-1") }
expect("and springs in from nothing at its top") do
  arriving&.first&.values_at("opacity", "scale") == [ 0, 0 ] && arriving[1]["scale"].between?(0.1, 0.9) && arriving[1]["opacity"].between?(0.1, 0.9) &&
    arriving.all? { |point| (point["top"] - arriving.last["top"]).abs < 1 } && seen["rest"].values_at("opacity", "scale") == [ 1, 1 ]
end
expect("the items below slide down to make room, not jump") do
  before, partway, after = arriving&.map { |point| point["below"] }
  after && before.abs < 1 && after > before + 20 && partway.between?(before + 2, after - 2)
end
expect("the second, streamed just after the first, comes a delay after it") do
  in_turn.call("arrival-2") && (at.call("arrival-2", "due") - at.call("arrival-1", "due")).between?(299, 301)
end

expect("a removed item shrinks away first, then goes") do
  leaving && leaving.map { |point| point["scale"] }.then { |full, partway, gone| full == 1 && partway.between?(0.1, 0.9) && gone.zero? } &&
    happened.call("arrival-1") == %w[added held shown sprung sprung gone]
end
expect("a replaced item shows at once, as it is") do
  seen["replaced"]&.values_at("opacity", "scale", "moving") == [ 1, 1, 0 ] && seen["replaced"]["display"] != "none" &&
    happened.call("arrival-2").tally.values_at("held", "added") == [ 1, 2 ]
end

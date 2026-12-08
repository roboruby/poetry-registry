# frozen_string_literal: true

# Items added after load arrive as the original's do: one at a time, a
# delay apart, after the server's own, each springing in from nothing at
# its top while the items below slide down; a removed item shrinks away
# before it goes, and a replaced one shows at once. Under reduced motion,
# where the proof starts, an added item shows at once. Then the steps turn
# motion on for the page (data-motion="full", the switch poetry-motion
# reads) and put back a copy of the list cut to its last three items at a
# 300 ms delay, so the controller connects again with a short sequence to
# keep. Turbo Streams sent from the page at set moments add two items,
# remove one and replace one, and every frame is read.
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

js(%(probeStream("prepend", "notifications", probeItem("arrival-0", "Arrival zero"))))
wait 0.4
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
    const read = (id) => {
      const item = document.getElementById(id);
      if (!item) return [false];
      const style = getComputedStyle(item);
      return [true, style.display, Number(style.opacity), Number(style.scale === "none" ? 1 : style.scale), item.textContent.trim()];
    };
    const started = performance.now();
    window.listReadings = [];
    const frame = () => {
      const now = performance.now() - started;
      const below = oldTop.getBoundingClientRect().top - copy.getBoundingClientRect().top;
      window.listReadings.push([now, read("arrival-1"), read("arrival-2"), below, Number(getComputedStyle(oldTop).opacity)]);
      if (now < 3300) requestAnimationFrame(frame);
    };
    list.replaceWith(copy);
    requestAnimationFrame(frame);
    setTimeout(() => probeStream("prepend", "notifications", probeItem("arrival-1", "Arrival one")), 100);
    setTimeout(() => probeStream("prepend", "notifications", probeItem("arrival-2", "Arrival two")), 150);
    setTimeout(() => probeStream("remove", "arrival-1"), 2000);
    setTimeout(() => probeStream("replace", "arrival-2", probeItem("arrival-2", "Arrival two again")), 2800);
    return true;
  })()
JS
wait 3.5
readings = js("window.listReadings")
between = ->(from, to) { readings.select { |time, *| time.between?(from, to) } }
shown = ->(reading) { reading[0] && reading[1] != "none" }
first = readings.find { |_, one, *| shown.call(one) }&.first
second = readings.find { |_, _, two, *| shown.call(two) }&.first
note("first and second arrival shown, ms after the list was put back", [ first&.round, second&.round ])

expect("the server's three items still come in turn: the top one by 0.6 s") do
  between.call(0, 450).any? { |*, top_opacity| top_opacity < 0.5 } && between.call(1000, 1900).all? { |*, top_opacity| top_opacity > 0.99 }
end
expect("an item streamed in at 0.1 s is in the list but held back") do
  between.call(250, 800).then { |held| held.any? && held.all? { |_, one, *| one[0] && one[1] == "none" } }
end
expect("it shows a delay after the server's last turn, at about 0.9 s") { first&.between?(850, 1_000) }
expect("and springs in from nothing at its top") do
  between.call(first, first + 120).any? { |_, one, *| one[3].between?(0.01, 0.9) && one[2] < 0.95 } &&
    between.call(first + 600, first + 1_000).then { |rest| rest.any? && rest.all? { |_, one, *| one[3] > 0.999 && one[2] > 0.999 } }
end
expect("the items below slide down to make room, not jump") do
  before = between.call(first - 60, first - 1).last&.at(3)
  after = between.call(first + 600, first + 700).last&.at(3)
  before && after && after > before + 20 &&
    between.call(first + 30, first + 200).any? { |*, below, _| below > before + 2 && below < after - 2 }
end
expect("the second, streamed at 0.15 s, comes a delay after the first") { first && second && (second - first).between?(250, 380) }

expect("a removed item shrinks away first, then goes") do
  between.call(2_050, 2_450).any? { |_, one, *| one[0] && one[2].between?(0.02, 0.98) && one[3] < 0.98 } &&
    between.call(2_700, 3_300).then { |gone| gone.any? && gone.none? { |_, one, *| one[0] } }
end
expect("a replaced item shows at once, as it is") do
  between.call(2_950, 3_300).then { |held| held.any? && held.all? { |_, _, two, *| shown.call(two) && two[2] > 0.999 && two[4] == "Arrival two again" } }
end

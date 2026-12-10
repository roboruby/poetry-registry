# frozen_string_literal: true

# The gradient tabs: a click on forest chooses it, shows its panel and
# hides ocean's, with the bubble under forest; a click back on ocean goes
# backward; ArrowRight moves to the next tab. With motion on, the panels
# pass each other: both on screen, the old one out of reach, a click or an
# arrow key on the tabs ignored until they have passed.
root = "#demo .cult-ui-direction-aware-tabs"
tab = ->(label) { %(Array.from(document.querySelectorAll('#{root} [role="tab"]')).find((tab) => tab.textContent.trim() === #{label.to_json})) }
look = lambda do |label|
  js(<<~JS)
    (() => {
      const tab = #{tab.call(label)};
      const panel = document.getElementById(tab.getAttribute("aria-controls"));
      const bubble = tab.querySelector('[data-slot="cult-ui-direction-aware-tabs-bubble"]');
      const drawn = bubble.getBoundingClientRect();
      const box = tab.getBoundingClientRect();
      return { selected: tab.getAttribute("aria-selected"), shown: panel.checkVisibility(), inert: panel.inert,
        bubble: getComputedStyle(bubble).visibility, offset: Math.round(drawn.left - box.left),
        width: Math.round(drawn.width - box.width), x: Math.round(parseFloat(getComputedStyle(panel).translate) || 0) };
    })()
  JS
end
chosen = ->(label) { look.call(label).values_at("selected", "shown", "bubble", "offset", "width") == [ "true", true, "visible", 0, 0 ] }
left = ->(label) { look.call(label).values_at("selected", "shown", "bubble") == [ "false", false, "hidden" ] }

expect("ocean is chosen at load, its panel shown, the bubble behind it") { chosen.call("ocean") }
expect("the other panels are hidden") { %w[forest default sunset].all? { |label| left.call(label) } }

click text: "forest"
expect("a click on forest chooses it and shows its panel, the bubble behind it") { chosen.call("forest") }
expect("and hides ocean's panel") { left.call("ocean") }
expect("the change went forward") { attr(root, "data-direction") == "forward" }

click text: "ocean"
expect("a click back on ocean chooses it again") { chosen.call("ocean") && left.call("forest") }
expect("and the change went backward") { attr(root, "data-direction") == "backward" }

focus "#{root} [role=\"tab\"][aria-selected=\"true\"]"
press "ArrowRight"
expect("ArrowRight moves to forest and shows its panel") { chosen.call("forest") && left.call("ocean") }
expect("and forest has the focus") { active.include?("forest") }

# Motion on, the passing held long enough to read it.
js(<<~JS)
  (() => {
    document.documentElement.dataset.motion = "full";
    const slow = document.createElement("style");
    slow.id = "cult-ui-direction-aware-tabs-probe-slow";
    slow.textContent = `#{root} [data-cult-ui-direction-aware-tabs-enter], #{root} [data-cult-ui-direction-aware-tabs-leave],
      #{root} [data-cult-ui-direction-aware-tabs-slide] { animation-duration: 60s !important; }`;
    document.head.append(slow);
    return true;
  })()
JS
click text: "sunset"
held = js(<<~JS)
  (() => {
    const running = document.getAnimations().filter((animation) => animation.animationName?.startsWith("community-cult-ui-direction-aware-tabs-"));
    running.forEach((animation) => { animation.pause(); animation.currentTime = 0; });
    return running.map((animation) => animation.animationName).sort();
  })()
JS
note("the motion a change to sunset runs", held)
expect("a change runs the bubble, the panel entering and the panel leaving") do
  held.include?("community-cult-ui-direction-aware-tabs-bubble") && held.include?("community-cult-ui-direction-aware-tabs-enter") &&
    held.include?("community-cult-ui-direction-aware-tabs-leave")
end
sunset = look.call("sunset")
forest = look.call("forest")
note("sunset and forest as they start to pass", { sunset: sunset, forest: forest })
expect("sunset's panel enters from 300 px on its side") { sunset["shown"] && sunset["x"] == 300 }
expect("forest's panel stays on screen, out of reach") { forest["shown"] && forest["inert"] && forest["selected"] == "false" }
expect("the bubble starts behind forest") do
  js(<<~JS)
    (() => {
      const bubble = #{tab.call("sunset")}.querySelector('[data-slot="cult-ui-direction-aware-tabs-bubble"]');
      return Math.round(bubble.getBoundingClientRect().left - #{tab.call("forest")}.getBoundingClientRect().left);
    })()
  JS
    .zero?
end

click text: "default"
expect("a click while the panels pass is ignored") { look.call("sunset")["selected"] == "true" && look.call("default")["selected"] == "false" }
focus "#{root} [role=\"tab\"][aria-selected=\"true\"]"
press "ArrowLeft"
expect("and so is an arrow key") { look.call("sunset")["selected"] == "true" && active.include?("sunset") }

js(<<~JS)
  (() => {
    document.getAnimations().filter((animation) => animation.animationName?.startsWith("community-cult-ui-direction-aware-tabs-"))
      .forEach((animation) => animation.finish());
    return true;
  })()
JS
wait 0.2
expect("once they have passed, forest's panel is hidden again") { left.call("forest") && !look.call("forest")["inert"] }
expect("and sunset's stays, the bubble behind it") { chosen.call("sunset") && look.call("sunset")["x"].zero? }
click text: "default"
expect("a click chooses again") { look.call("default")["selected"] == "true" && attr(root, "data-direction") == "backward" }
js(<<~JS)
  (() => {
    document.getAnimations().filter((animation) => animation.animationName?.startsWith("community-cult-ui-direction-aware-tabs-"))
      .forEach((animation) => animation.finish());
    document.getElementById("cult-ui-direction-aware-tabs-probe-slow")?.remove();
    delete document.documentElement.dataset.motion;
    return true;
  })()
JS

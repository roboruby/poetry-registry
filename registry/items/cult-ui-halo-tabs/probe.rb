# frozen_string_literal: true

# The underline set and the pill set: a click on a tab shows its panel and
# the indicator glides to the tab's left and width; the arrow keys move the
# tab and the indicator follows. Reduced motion lands the indicator at once,
# and motion on gives it its 300 ms glide.
sets = { "underline" => %w[Overview Usage Billing], "pill" => %w[Design Code Preview] }

fits = lambda do |set, label|
  js(<<~JS)
    (() => {
      const root = document.querySelector('#demo [data-slot="cult-ui-halo-tabs"][data-variant="#{set}"]');
      const tab = Array.from(root.querySelectorAll('[role="tab"]')).find((each) => each.textContent.trim() === #{label.to_json});
      const indicator = root.querySelector('[data-slot="cult-ui-halo-tabs-indicator"]').getBoundingClientRect();
      const box = tab.getBoundingClientRect();
      return root.hasAttribute("data-placed") && Math.abs(indicator.left - box.left) < 0.6 && Math.abs(indicator.width - box.width) < 0.6;
    })()
  JS
end
polled = lambda do |&check|
  deadline = Time.now + 3
  loop do
    return true if check.call
    return false if Time.now > deadline

    wait 0.05
  end
end
shown = lambda do |set, label|
  js(<<~JS)
    (() => {
      const root = document.querySelector('#demo [data-slot="cult-ui-halo-tabs"][data-variant="#{set}"]');
      const tab = Array.from(root.querySelectorAll('[role="tab"]')).find((each) => each.textContent.trim() === #{label.to_json});
      const panel = document.getElementById(tab.getAttribute("aria-controls"));
      return tab.getAttribute("aria-selected") === "true" && panel.checkVisibility();
    })()
  JS
end

sets.each do |set, (first, second, third)|
  root = %(#demo [data-slot="cult-ui-halo-tabs"][data-variant="#{set}"])
  expect("#{set}: the indicator is placed over #{first} at load") { polled.call { fits.call(set, first) } }
  expect("#{set}: #{first}'s panel is the one shown") { shown.call(set, first) }

  click %(#{root} [role="tab"][data-value="#{second.downcase}"])
  expect("#{set}: a click on #{second} shows its panel") { shown.call(set, second) }
  expect("#{set}: and the indicator moves to #{second}") { polled.call { fits.call(set, second) } }

  focus %(#{root} [role="tab"][aria-selected="true"])
  press "ArrowRight"
  expect("#{set}: ArrowRight moves to #{third} and shows its panel") { polled.call { shown.call(set, third) } }
  expect("#{set}: and the indicator follows") { polled.call { fits.call(set, third) } }

  press "ArrowLeft"
  expect("#{set}: ArrowLeft goes back to #{second}") { polled.call { shown.call(set, second) && fits.call(set, second) } }
end

indicator = %(#demo [data-slot="cult-ui-halo-tabs"][data-variant="pill"] [data-slot="cult-ui-halo-tabs-indicator"])
expect("under reduced motion the indicator has no transition") do
  js(%(getComputedStyle(document.querySelector('#{indicator}')).transitionProperty)) == "none"
end

js(%(document.documentElement.dataset.motion = "full"; true))
expect("with motion on it glides over 300 ms on left, width, top and height") do
  js(<<~JS)
    (() => {
      const style = getComputedStyle(document.querySelector('#{indicator}'));
      return style.transitionDuration.split(", ").every((value) => value === "0.3s") &&
        ["left", "width", "top", "height"].every((name) => style.transitionProperty.split(", ").includes(name));
    })()
  JS
end
js(%(delete document.documentElement.dataset.motion; true))

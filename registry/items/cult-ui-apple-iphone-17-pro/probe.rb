# frozen_string_literal: true

# A click on the screen steps the island through the demo's sizes, and
# the pill names each one; Enter and Space on the focused island step it
# too; each step dispatches change. The gold swatch paints the frame gold
# and is the pressed one, and a click on it does not step the island.
# Each state is waited for up to a deadline: the machine may be loaded.
phone = "#apple-iphone-17-pro-demo"
island = '[data-slot="cult-ui-apple-iphone17-pro-island"]'
content = '[data-slot="cult-ui-apple-iphone17-pro-content"]'
label = 'output[data-cult-ui-apple-iphone-17-pro-for="apple-iphone-17-pro-demo"]'
size = -> { attr(island, "data-size") }
panel = ->(name) { "[data-slot=\"cult-ui-apple-iphone17-pro-#{name}\"]" }

hold = lambda do |what, seconds = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  sleep 0.05 until check.call || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
  expect(what) { check.call }
end

js(%((() => { window.cultUiIphoneSteps = []; document.addEventListener("community--cult-ui-apple-iphone-17-pro:change", (event) => window.cultUiIphoneSteps.push(event.detail.size)); return true; })()))

expect("the island starts at default, named as a button") { size.call == "default" && attr(island, "aria-label") == "Dynamic Island" }
expect("and the pill says so") { text(label) == "default" }
expect("its content is hidden at default") { !visible?(content) }

click text: "iPhone 17 Pro Max"
hold.("a click on the screen expands the island") { size.call == "expanded" && attr(island, "aria-expanded") == "true" }
hold.("the pill reads Current: expanded") { text(label) == "expanded" }
hold.("and the expanded content shows") { visible?(content) && visible?(panel.("expanded")) }

click text: "iPhone 17 Pro Max"
hold.("the next click takes it to large") { size.call == "large" && visible?(panel.("large")) && !visible?(panel.("expanded")) }
click text: "iPhone 17 Pro Max"
hold.("then ultra") { size.call == "ultra" && text(label) == "ultra" && visible?(panel.("ultra")) }
click text: "iPhone 17 Pro Max"
hold.("and back to default") { size.call == "default" && text(label) == "default" && attr(island, "aria-expanded") == "false" }
hold.("where the content is hidden again") { !visible?(content) }

focus island
press "Enter"
hold.("Enter on the focused island steps it to expanded") { size.call == "expanded" && text(label) == "expanded" }
press " "
hold.("and Space to large") { size.call == "large" }
hold.("each step dispatched change with its size") do
  js("window.cultUiIphoneSteps") == %w[expanded large ultra default expanded large]
end

click '[aria-label="Gold"]'
hold.("the gold swatch paints the frame gold") do
  attr(phone, "data-frame-color") == "gold" &&
    js(%(getComputedStyle(document.querySelector('[data-slot="cult-ui-apple-iphone17-pro-frame"]')).backgroundImage)).include?("rgb(255, 149, 68)")
end
hold.("and is the pressed swatch") { attr('[aria-label="Gold"]', "aria-pressed") == "true" && attr('[aria-label="Graphite"]', "aria-pressed") == "false" }
expect("a click on a swatch does not step the island") { size.call == "large" }

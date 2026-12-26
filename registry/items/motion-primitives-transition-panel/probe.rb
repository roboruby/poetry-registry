# frozen_string_literal: true

# The card eases from one panel's height to the next one's as its panels
# slide, as the original's card demo does by measuring them: Next and
# Previous step through panels of different heights, and the panels' box
# passes through the heights between before it rests at the new one's.
# The keyframes run only without a reduced-motion preference, and the
# probe runs with one, so the steps turn the preference off for the page.
box = '[data-directional="true"] [data-slot="motion-primitives-transition-panel-viewport"]'
height = -> { js(%{document.querySelector('#{box}').getBoundingClientRect().height}) }
watch = lambda do
  js(<<~JS)
    (() => {
      const box = document.querySelector('#{box}');
      window.heights = [];
      const until = performance.now() + 700;
      const frame = () => {
        window.heights.push(box.getBoundingClientRect().height);
        if (performance.now() < until) requestAnimationFrame(frame);
      };
      requestAnimationFrame(frame);
      return true;
    })()
  JS
end
# Whether the recorded heights pass between two, not only jump.
eased = lambda do |from, to|
  js("window.heights").count { _1 > [ from, to ].min + 1 && _1 < [ from, to ].max - 1 } >= 2
end

motion = lambda do |preference|
  @page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" },
                                                        { name: "prefers-reduced-motion", value: preference } ])
end
motion.("no-preference")
brand = height.call
watch.call
click text: "Next"
wait 0.8
product = height.call
note("the card's panels' heights, Brand then Product", [ brand, product ])
expect("Product is taller than Brand") { product > brand + 10 }
expect("Next eases the card from Brand's height to Product's") { eased.(brand, product) }
expect("Product's panel shows") { text(box).start_with?("Product") }
watch.call
click text: "Next"
wait 0.8
website = height.call
expect("Next again eases it down to Website's") { website < product - 10 && eased.(product, website) }
watch.call
click text: "Previous"
wait 0.8
expect("Previous eases it back up to Product's") { (height.call - product).abs < 1 && eased.(website, product) }
motion.("reduce")

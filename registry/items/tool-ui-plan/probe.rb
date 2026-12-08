# frozen_string_literal: true

# The first plan folds three rows under "3 more". The rows shown on load
# enter with a stagger; the folded rows do not, so opening the fold shows
# them at rest instead of playing the entrance again each time.
fold = '[data-tool-ui-id="plan-billing"] [data-slot="tool-ui-plan-more"]'
folded_rows = "#{fold} [data-slot=\"tool-ui-plan-todo\"]"
entering = lambda do |selector|
  js(<<~JS)
    Array.from(document.querySelectorAll(#{selector.to_json})).filter((row) =>
      row.className.includes("community-tool-ui-plan-enter") ||
      row.getAnimations().some((animation) => animation.animationName === "community-tool-ui-plan-enter")
    ).length
  JS
end

expect("the four rows shown on load enter") do
  entering.call('[data-tool-ui-id="plan-billing"] [data-slot="tool-ui-plan-todo"]') == 4
end
click text: "3 more"
expect("the fold opens") { visible?(folded_rows) }
expect("and its three rows carry no entrance") { count(folded_rows) == 3 && entering.call(folded_rows).zero? }
click text: "3 more"
click text: "3 more"
expect("nor do they on a second opening") { visible?(folded_rows) && entering.call(folded_rows).zero? }

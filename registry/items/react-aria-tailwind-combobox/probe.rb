# frozen_string_literal: true

# The open Sections list: each header is the original's DropdownSection
# header (sticky, blurred, 14px semibold, flush with the list's edges), and
# when a filter hides the first section the next one leads the list.
root = %(Array.from(document.querySelectorAll('[data-slot="react-aria-css-combobox"]')).find((r) => r.querySelector('label').textContent.trim() === "Sections"))
list = "#{root}.querySelector('[data-slot=\"react-aria-css-combobox-list\"]')"
header = ->(index) { "#{list}.querySelectorAll('[data-slot=\"react-aria-css-combobox-header\"]')[#{index}]" }
style = ->(at, property) { js(%(getComputedStyle(#{at}).#{property})) }
lead = ->(index) { style.("#{list}.querySelectorAll('[data-slot=\"react-aria-css-combobox-section\"]')[#{index}]", "marginTop") }

expect("the list shows two sections") { js(%(Array.from(#{list}.querySelectorAll('[role="group"]')).filter((g) => !g.hidden).length)) == 2 }
expect("a header sticks 5px above the list's top") { style.(header.(0), "position") == "sticky" && style.(header.(0), "top") == "-5px" }
expect("it is blurred") { style.(header.(0), "backdropFilter").include?("blur") }
expect("its words are 14px semibold in the muted foreground") do
  style.(header.(0), "fontSize") == "14px" && style.(header.(0), "fontWeight") == "600" &&
    js(%((() => { const probe = document.createElement("span"); probe.style.color = "var(--muted-foreground)"; #{list}.append(probe); const muted = getComputedStyle(probe).color; probe.remove(); return getComputedStyle(#{header.(0)}).color === muted })()))
end
expect("it spans the list's edges") { js(%(Math.round(#{header.(0)}.getBoundingClientRect().width) === Math.round(#{list}.clientWidth))) }
expect("the first section leads the list 5px higher, the second does not") { lead.(0) == "-5px" && lead.(1) == "0px" }
expect("the row under a header starts 4px below it") do
  js(%((() => { const h = #{header.(1)}; return Math.round(h.nextElementSibling.getBoundingClientRect().top - h.getBoundingClientRect().bottom) === 4 })()))
end

# Typing a query that matches nothing, then one that leaves only the
# second section: it now leads the list.
js(%((() => { #{root}.querySelector('input[role="combobox"]').focus(); return true })()))
type "zzz"
wait 0.2
expect("a query that matches nothing hides both sections") { js(%(Array.from(#{list}.querySelectorAll('[role="group"]')).filter((g) => !g.hidden).length)) == 0 }
js(%((() => { const i = #{root}.querySelector('input[role="combobox"]'); i.value = ""; i.dispatchEvent(new Event("input", { bubbles: true })); return true })()))
type "carr"
wait 0.2
expect("typing carr leaves the Vegetables section alone") { js(%(Array.from(#{list}.querySelectorAll('[role="group"]')).filter((g) => !g.hidden).map((g) => g.querySelector("header").textContent))) == [ "Vegetables" ] }
expect("and it leads the list 5px higher") { lead.(1) == "-5px" }
# The probe runs with motion reduced: nothing takes time then, unless the page says data-motion="full".
parts_that_move = [
  '.react-aria-tailwind-combobox [data-slot="react-aria-css-combobox-field"]',
  '.react-aria-tailwind-combobox [data-slot="react-aria-css-combobox-button"]',
  '.react-aria-tailwind-combobox [data-slot="popover-content"].react-aria-css-popover'
]
lengths = lambda do |setting|
  js(<<~JS)
    (() => {
      const root = document.documentElement;
      if (#{setting.to_json}) root.dataset.motion = #{setting.to_json};
      const read = #{parts_that_move.to_json}.map((part) => getComputedStyle(document.querySelector(part)).transitionDuration);
      delete root.dataset.motion;
      return read;
    })()
  JS
end
expect("with motion reduced the list shows and the field and its button change at once, and over the original's time under data-motion=\"full\"") do
  lengths.call(nil) == [ "0s" ] * 3 && lengths.call("full") == [ "0.15s, 0.15s", "0.15s", "0.15s" ]
end

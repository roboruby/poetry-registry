# frozen_string_literal: true

# Each select names its form as the place its popup goes while open, so the
# popup stays inside the restyle's class and its rules reach no other
# select's popup. The open select's options sit in sections whose headers
# stick to the top of the list as it scrolls.
open_form = "#react-aria-tailwind-select-open"
popup_in = ->(form) { %(document.querySelector('#{form} > [data-slot="select-content"]')) }
radius = ->(element) { js(%(getComputedStyle(#{element}).borderTopLeftRadius)) }
# The theme's --radius-xl, as a length, read off a probe element inside the scope.
corner = js(<<~JS)
  (() => {
    const probe = document.createElement("div")
    probe.style.borderTopLeftRadius = "var(--radius-xl)"
    document.querySelector("#{open_form}").append(probe)
    const length = getComputedStyle(probe).borderTopLeftRadius
    probe.remove()
    return length
  })()
JS
note "the theme's rounded-xl", corner

expect("the open select's popup has moved into its form") { js(%(!!#{popup_in.call(open_form)} && !#{popup_in.call(open_form)}.hidden)) }
expect("and wears the restyle's rounded-xl corner") { radius.call(popup_in.call(open_form)) == corner }
expect("a select popup outside the class keeps Poetry's own corner") do
  js(<<~JS)
    (() => {
      const copy = #{popup_in.call(open_form)}.cloneNode(true)
      copy.removeAttribute("id")
      copy.querySelectorAll("[id]").forEach((element) => element.removeAttribute("id"))
      document.body.append(copy)
      const corner = getComputedStyle(copy).borderTopLeftRadius
      copy.remove()
      return corner !== "#{corner}"
    })()
  JS
end

header = ->(index) { %(#{popup_in.call(open_form)}.querySelectorAll('[data-slot="select-label"]')[#{index}]) }
expect("each section has a sticky header 5px above the top") do
  js(%([0, 1].every((index) => { const style = getComputedStyle(#{header.call("index")}); return style.position === "sticky" && style.top === "-5px" })))
end
expect("the header blurs the rows that pass under it") { js(%(getComputedStyle(#{header.call(0)}).backdropFilter)).include?("blur") }
note "header background", js(%(getComputedStyle(#{header.call(0)}).backgroundColor))
js(%((() => { const list = #{popup_in.call(open_form)}; list.style.maxHeight = "100px"; list.scrollTop = list.scrollHeight })()))
wait 0.3
expect("held to 100px and scrolled to the end, the Reptiles header sticks 5px above the list's top") do
  js(<<~JS)
    (() => {
      const list = #{popup_in.call(open_form)}
      const top = list.getBoundingClientRect().top + list.clientTop
      const box = #{header.call(1)}.getBoundingClientRect()
      return list.scrollTop > 0 && Math.abs(box.top - (top - 5)) <= 1.5
    })()
  JS
end
note "the open list's scroll range", js(%(#{popup_in.call(open_form)}.scrollHeight - #{popup_in.call(open_form)}.clientHeight))

press "Escape"
wait 0.4
expect("Escape closes the open select") { js(%(document.querySelector('#{open_form} [data-slot="select-trigger"]').getAttribute("aria-expanded") !== "true")) }
click %(#react-aria-tailwind-select-prefs [data-slot="select-trigger"])
wait 0.4
expect("a click opens Favorite animal's popup inside its own form") do
  js(%(!!#{popup_in.call("#react-aria-tailwind-select-prefs")} && !#{popup_in.call("#react-aria-tailwind-select-prefs")}.hidden))
end
expect("and it wears the restyle's corner too") { radius.call(popup_in.call("#react-aria-tailwind-select-prefs")) == corner }
expect("the row fill reaches it from the form") do
  js(%(getComputedStyle(#{popup_in.call("#react-aria-tailwind-select-prefs")}).getPropertyValue("--community-react-aria-tailwind-select-fill"))).to_s.strip != ""
end
press "Escape"
wait 0.4
expect("closed, the popup returns home inside the select") do
  js(%(!document.querySelector('#react-aria-tailwind-select-prefs > [data-slot="select-content"]')))
end

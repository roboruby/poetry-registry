# The combo box's popup escapes a clipping card, sections hide as they
# empty, custom values stay, and options can come from the host.
root = ->(label) { %(Array.from(document.querySelectorAll('[data-slot="react-aria-css-combobox"]')).find((r) => r.querySelector('label').textContent.trim() === #{label.to_json})) }
input = ->(label) { "#{root.(label)}.querySelector('input[role=\"combobox\"]')" }
popup = ->(label) { "#{root.(label)}.querySelector('[data-slot=\"popover-content\"]')" }
field_values = ->(label) { js(%(Array.from(#{root.(label)}.querySelectorAll('[data-slot="react-aria-css-combobox-fields"] input'), (i) => i.value))) }
shown = ->(label) { js(%(Array.from(#{popup.(label)}.querySelectorAll('[role="option"]')).filter((o) => o.checkVisibility()).map((o) => o.dataset.label))) }
focus_on = ->(label) { js(%((() => { #{input.(label)}.focus(); return true })())) }
clear = ->(label) { js(%((() => { const i = #{input.(label)}; i.value = ""; i.dispatchEvent(new Event("input", { bubbles: true })); return true })())) }

# A card with overflow hidden: the open list shows whole, past the card.
js(%((() => { #{root.("In a clipped card")}.querySelector('[data-slot="react-aria-css-combobox-button"]').scrollIntoView({ block: "start" }); return true })()))
click "[aria-label='Show suggestions In a clipped card']"
expect("the list opens in the top layer") { js(%(#{popup.("In a clipped card")}.matches(":popover-open"))) }
expect("its last option is under the pointer, not clipped by the card") do
  js(%((() => { const last = Array.from(#{popup.("In a clipped card")}.querySelectorAll('[role="option"]')).at(-1); const b = last.getBoundingClientRect(); const card = #{root.("In a clipped card")}.parentElement.getBoundingClientRect(); const hit = document.elementFromPoint(b.x + b.width / 2, b.y + b.height / 2); return b.top > card.bottom && last.contains(hit); })()))
end
press "Escape"
wait 0.4
expect("Escape closes it and leaves the top layer") { !js(%(#{popup.("In a clipped card")}.matches(":popover-open"))) && js(%(#{popup.("In a clipped card")}.hidden)) }

# Sections: both show, a filter that empties one hides it.
focus_on.("Preferred fruit")
press "ArrowDown"
expect("the list opens with both sections") { js(%(Array.from(#{popup.("Preferred fruit")}.querySelectorAll('[role="group"]')).filter((g) => !g.hidden).length)) == 2 }
type "carr"
wait 0.2
expect("typing carr leaves only Carrots, and its section") { shown.("Preferred fruit") == [ "Carrots" ] && js(%(Array.from(#{popup.("Preferred fruit")}.querySelectorAll('[role="group"]')).filter((g) => !g.hidden).map((g) => g.querySelector("header").textContent))) == [ "Vegetable" ] }
press "ArrowDown"
press "Enter"
expect("Enter picks Carrots") { js(%(#{input.("Preferred fruit")}.value)) == "Carrots" && field_values.("Preferred fruit") == [ "carrots" ] }

# A custom value: text that names no option stays as the value.
expect("the custom value renders in the field") { js(%(#{input.("Snack")}.value)) == "Mango" && field_values.("Snack") == [ "Mango" ] }
focus_on.("Snack")
clear.("Snack")
type "Kiwi"
press "Tab"
wait 0.3
expect("blur keeps Kiwi as the value") { js(%(#{input.("Snack")}.value)) == "Kiwi" && field_values.("Snack") == [ "Kiwi" ] }
focus_on.("Snack")
clear.("Snack")
type "Banana"
press "Enter"
wait 0.3
expect("Enter on text that names an option picks it") { field_values.("Snack") == [ "banana" ] && js(%(#{popup.("Snack")}.querySelector('[data-value="banana"]').hasAttribute("data-selected"))) }
clear.("Snack")
type "an"
press "Escape"
expect("Escape with an option picked puts its label back") { js(%(#{input.("Snack")}.value)) == "Banana" }
focus_on.("Pet")
clear.("Pet")
type "Zebra"
press "Tab"
wait 0.3
expect("without custom values, blur puts the pick back") { js(%(#{input.("Pet")}.value)) == "Kangaroo" && field_values.("Pet") == [ "kangaroo" ] }

# Options from the host: src set on the first field, the request answered here.
js(<<~JS)
  (() => {
    window.__asked = [];
    window.fetch = (url) => {
      window.__asked.push(String(url));
      const q = new URL(url).searchParams.get("q").toLowerCase();
      const people = [{ value: "luke", label: "Luke Skywalker" }, { value: "leia", label: "Leia Organa" }, { value: "han", label: "Han Solo" }];
      const body = JSON.stringify(people.filter((p) => p.label.toLowerCase().includes(q)));
      return Promise.resolve(new Response(body, { headers: { "Content-Type": "application/json" } }));
    };
    #{root.("Favorite animal")}.setAttribute("data-community--react-aria-css-combobox-src-value", "/people");
    return true;
  })()
JS
focus_on.("Favorite animal")
type "e"
wait 0.6
expect("typing asks the host once the keys stop") { js("window.__asked").size == 1 && js("window.__asked")[0].end_with?("/people?q=e") }
expect("the list shows what the host answered") { shown.("Favorite animal") == [ "Luke Skywalker", "Leia Organa" ] && js(%(#{popup.("Favorite animal")}.matches(":popover-open"))) }
expect("and says how many") { text(%([data-slot="react-aria-css-combobox-announcer"])) == "2 options available." }
press "ArrowDown"
press "ArrowDown"
press "Enter"
expect("Enter picks a loaded option") { js(%(#{input.("Favorite animal")}.value)) == "Leia Organa" && field_values.("Favorite animal") == [ "leia" ] }
# The probe runs with motion reduced: nothing takes time then, unless the page says data-motion="full".
parts_that_move = [
  '[data-slot="react-aria-css-combobox-input"]',
  '[data-slot="react-aria-css-combobox"] [data-slot="popover-content"]'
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
expect("with motion reduced the field's edge changes and the list shows at once, and over the original's time under data-motion=\"full\"") do
  lengths.call(nil) == [ "0s" ] * 2 && lengths.call("full") == [ "0.2s", "0.2s, 0.2s" ]
end
